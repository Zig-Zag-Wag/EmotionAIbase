import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:reference/providers/providers.dart';
import 'package:reference/services/gateway_adapters.dart';
import 'package:reference/services/gateway_config.dart';
import 'package:reference/services/gateway_ports.dart';

import 'support/test_storage.dart';

class _RecordingReplyGenerator implements ReplyGeneratorPort {
  DialogueRequest? lastRequest;

  @override
  Future<DialogueReply> generate(DialogueRequest request) async {
    lastRequest = request;
    return const DialogueReply(text: 'local-fallback');
  }
}

class _FailingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    throw StateError('offline');
  }
}

class _StubClient extends http.BaseClient {
  _StubClient(this.body);

  final String body;
  http.BaseRequest? lastRequest;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequest = request;
    return http.StreamedResponse(
      Stream<List<int>>.fromIterable(<List<int>>[utf8.encode(body)]),
      200,
    );
  }
}

DialogueRequest _request() {
  return DialogueRequest(
    sessionId: 'session-1',
    characterId: 'character-1',
    userText: 'hello',
    toneId: 'gentle',
    character: CharacterCard(
      id: 'character-1',
      name: 'Test',
      personality: 'calm',
      toneRef: 'gentle',
      backstory: 'backstory',
      relationshipSetting: 'friend',
      goals: 'chat',
      taboos: 'none',
      personaType: PersonaType.friend,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
    ),
    locale: 'en',
  );
}

void main() {
  // just_audio/audio_session register method channels during construction.
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer buildContainer(TestStorage storage) {
    final container = ProviderContainer(
      overrides: [
        storageServiceProvider.overrideWith((Ref ref) async => storage),
        adapterBundleProvider.overrideWith(
          (Ref ref) async => LocalAdapters(storage),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('configured gateway resolves to GatewayAdapters in remote mode', () async {
    final container = buildContainer(TestStorage());
    await container
        .read(gatewayConfigControllerProvider.notifier)
        .save(baseUrl: 'http://127.0.0.1:8787', token: 'test-token');
    await container
        .read(adapterModeProvider.notifier)
        .setMode(AdapterMode.remote);

    final runtime = await container.read(resolvedAdapterProvider.future);
    expect(runtime.mode, AdapterMode.remote);
    expect(runtime.status, AdapterStatus.remote);
    expect(runtime.bundle, isA<GatewayAdapters>());
    expect(runtime.bundle, isA<LocalAdapters>());
    expect(runtime.failureCode, isNull);

    // The runtime still recognizes the subclass, so C1 stays available.
    final sessionPort = await container.read(sessionPortProvider.future);
    expect(sessionPort, isNotNull);
  });

  test('unconfigured gateway degrades to the local bundle', () async {
    final container = buildContainer(TestStorage());
    await container
        .read(adapterModeProvider.notifier)
        .setMode(AdapterMode.remote);

    final runtime = await container.read(resolvedAdapterProvider.future);
    expect(runtime.mode, AdapterMode.remote);
    expect(runtime.status, AdapterStatus.degraded);
    expect(runtime.bundle, isA<LocalAdapters>());
    expect(runtime.bundle, isNot(isA<GatewayAdapters>()));
    expect(runtime.failureCode, isNotNull);
  });

  test('reply generator silently falls back on network failure', () async {
    final fallback = _RecordingReplyGenerator();
    final port = GatewayReplyGeneratorPort(
      baseUrl: 'http://127.0.0.1:1',
      token: '',
      fallback: fallback,
      client: _FailingClient(),
    );

    final reply = await port.generate(_request());
    expect(reply.text, 'local-fallback');
    expect(fallback.lastRequest, isNotNull);
  });

  test('reply generator parses chat response and builds a persona prompt',
      () async {
    final client = _StubClient(
      '{"choices":[{"message":{"content":"hi from gateway"}}]}',
    );
    final port = GatewayReplyGeneratorPort(
      baseUrl: 'http://gateway.test/',
      token: 'secret',
      fallback: _RecordingReplyGenerator(),
      client: client,
    );

    final reply = await port.generate(_request());
    expect(reply.text, 'hi from gateway');
    expect(reply.characterId, 'character-1');
    expect(reply.toneId, 'gentle');

    final request = client.lastRequest!;
    expect(request.headers['X-Gateway-Token'], 'secret');
    final payload = jsonDecode((request as http.Request).body) as Map<String, dynamic>;
    expect(payload['stream'], isFalse);
    final messages = payload['messages'] as List<dynamic>;
    expect(messages.first['role'], 'system');
    expect(messages.first['content'], contains('Name: Test'));
    expect(messages.last['role'], 'user');
    expect(messages.last['content'], 'hello');
  });
}

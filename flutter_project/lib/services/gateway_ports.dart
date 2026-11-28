import 'dart:convert';

import 'package:foundation/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

/// Request timeout for gateway calls. Failures degrade silently to local ports.
const Duration _gatewayTimeout = Duration(seconds: 20);

String _endpoint(String baseUrl, String path) {
  final normalized = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  return Uri.parse('$normalized$path').toString();
}

Map<String, String> _headers(String token) {
  final headers = <String, String>{'content-type': 'application/json'};
  if (token.trim().isNotEmpty) {
    headers['X-Gateway-Token'] = token.trim();
  }
  return headers;
}

/// ReplyGeneratorPort backed by POST /v1/chat, with a local fallback on any
/// network, HTTP or parsing failure. Never throws into the UI.
final class GatewayReplyGeneratorPort implements ReplyGeneratorPort {
  const GatewayReplyGeneratorPort({
    required this.baseUrl,
    required this.token,
    required this.fallback,
    this.client,
  });

  final String baseUrl;
  final String token;
  final ReplyGeneratorPort fallback;
  final http.Client? client;

  @override
  Future<DialogueReply> generate(DialogueRequest request) async {
    try {
      final ownedClient = client ?? http.Client();
      try {
        final response = await ownedClient
            .post(
              Uri.parse(_endpoint(baseUrl, '/v1/chat')),
              headers: _headers(token),
              body: jsonEncode(<String, Object?>{
                'messages': <Map<String, String>>[
                  <String, String>{
                    'role': 'system',
                    'content': _buildSystemPrompt(request),
                  },
                  <String, String>{'role': 'user', 'content': request.userText},
                ],
                'stream': false,
              }),
            )
            .timeout(_gatewayTimeout);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return fallback.generate(request);
        }
        final text = _readContent(jsonDecode(response.body));
        if (text == null || text.trim().isEmpty) {
          return fallback.generate(request);
        }
        return DialogueReply(
          text: text.trim(),
          characterId: request.characterId,
          toneId: request.toneId,
        );
      } finally {
        if (client == null) {
          ownedClient.close();
        }
      }
    } on Object {
      return fallback.generate(request);
    }
  }

  /// Builds the persona system prompt from the six elements, habits, recalled
  /// memories and locale carried by the request.
  static String _buildSystemPrompt(DialogueRequest request) {
    final buffer = StringBuffer()
      ..writeln(
        'You are roleplaying a character in an emotional-companion dialogue.',
      )
      ..writeln("Reply with only the character's spoken words; no narration.");
    final character = request.character;
    if (character != null) {
      buffer
        ..writeln('Name: ${character.name}')
        ..writeln('Personality: ${character.personality}')
        ..writeln('Tone: ${character.toneRef}')
        ..writeln('Backstory: ${character.backstory}')
        ..writeln('Relationship: ${character.relationshipSetting}')
        ..writeln('Goals: ${character.goals}')
        ..writeln('Taboos: ${character.taboos}');
    }
    final habits = request.habits;
    if (habits != null) {
      final characterHabits = habits.characterHabits
          .map((entry) => entry.content.trim())
          .where((content) => content.isNotEmpty)
          .toList();
      final preferences = habits.userPreferenceHabits
          .map((entry) => entry.content.trim())
          .where((content) => content.isNotEmpty)
          .toList();
      if (characterHabits.isNotEmpty) {
        buffer.writeln('Character habits: ${characterHabits.join('; ')}');
      }
      if (preferences.isNotEmpty) {
        buffer.writeln('User preferences: ${preferences.join('; ')}');
      }
    }
    if (request.recalledMemories.isNotEmpty) {
      buffer.writeln('Recalled memories:');
      for (final memory in request.recalledMemories) {
        buffer.writeln('- [${memory.category.wireValue}] ${memory.content}');
      }
    }
    final locale = request.locale;
    if (locale != null && locale.isNotEmpty) {
      buffer.writeln('Reply in the user language (locale: $locale).');
    }
    return buffer.toString();
  }

  static String? _readContent(Object? decoded) {
    if (decoded is! Map<Object?, Object?>) {
      return null;
    }
    final choices = decoded['choices'];
    if (choices is! List<Object?> || choices.isEmpty) {
      return null;
    }
    final first = choices.first;
    if (first is! Map<Object?, Object?>) {
      return null;
    }
    final message = first['message'];
    if (message is! Map<Object?, Object?>) {
      return null;
    }
    final content = message['content'];
    return content is String ? content : null;
  }
}

/// AudioOutputPort backed by POST /v1/tts. Audio bytes are played with
/// just_audio; any failure returns silently so the text reply still completes.
final class GatewayAudioOutputPort implements AudioOutputPort {
  GatewayAudioOutputPort({
    required this.baseUrl,
    required this.token,
    AudioPlayer? player,
    this._client,
  }) : _player = player ?? AudioPlayer();

  final String baseUrl;
  final String token;
  final AudioPlayer _player;
  final http.Client? _client;

  @override
  Future<void> speak(VoiceUtterance utterance) async {
    try {
      final client = _client ?? http.Client();
      try {
        final response = await client
            .post(
              Uri.parse(_endpoint(baseUrl, '/v1/tts')),
              headers: _headers(token),
              body: jsonEncode(<String, Object?>{
                'input': utterance.text,
                'voice': utterance.timbre.id,
                'response_format': 'mp3',
                'style': utterance.tone.id,
                // The gateway maps toneStyleId to the upstream style field.
                'toneStyleId': utterance.tone.id,
              }),
            )
            .timeout(_gatewayTimeout);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return;
        }
        final bytes = response.bodyBytes;
        if (bytes.isEmpty) {
          return;
        }
        await _player.stop();
        await _player.setAudioSource(
          AudioSource.uri(
            Uri.dataFromBytes(bytes, mimeType: 'audio/mpeg'),
          ),
        );
        await _player.play();
      } finally {
        if (_client == null) {
          client.close();
        }
      }
    } on Object {
      // Text-only degradation: never break the session on audio failure.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } on Object {
      // Stop is best-effort; the UI already returned to idle.
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}

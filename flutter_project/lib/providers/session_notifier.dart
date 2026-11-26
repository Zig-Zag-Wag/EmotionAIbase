import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import 'repository_providers.dart';

/// UI-facing phase of the C1 state machine (architecture §5.4).
enum SessionPhase {
  idle,
  loading,
  listening,
  processing,
  speaking,
  done,
  error,
}

/// Immutable snapshot consumed by the session page.
final class SessionViewState {
  const SessionViewState({
    this.phase = SessionPhase.idle,
    this.transcript = const <String>[],
    this.failureCode,
  });

  final SessionPhase phase;
  final List<String> transcript;
  final String? failureCode;
}

/// L3: consumes VoiceInteractionPort events and keeps session state across rebuilds.
final AsyncNotifierProvider<ActiveSessionNotifier, SessionViewState>
    activeSessionProvider =
    AsyncNotifierProvider<ActiveSessionNotifier, SessionViewState>(
  ActiveSessionNotifier.new,
);

class ActiveSessionNotifier extends AsyncNotifier<SessionViewState> {
  StreamSubscription<SessionEvent>? _subscription;

  @override
  SessionViewState build() {
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      _subscription = null;
    });
    return const SessionViewState();
  }

  Future<void> start({
    required String characterId,
    required String userText,
  }) async {
    await _subscription?.cancel();
    state = const AsyncData(SessionViewState(phase: SessionPhase.loading));
    try {
      final port = await ref.read(sessionPortProvider.future);
      final now = DateTime.now().microsecondsSinceEpoch;
      final stream = port.runSession(
        SessionRequest(
          sessionId: 'session-$now',
          characterId: characterId,
          initialUserText: userText,
        ),
      );
      _subscription = stream.listen(
        _onEvent,
        onError: (Object error) => _fail(error.runtimeType.toString()),
      );
    } on Object catch (error) {
      _fail(error.runtimeType.toString());
    }
  }

  Future<void> cancel() async {
    await _subscription?.cancel();
    _subscription = null;
    try {
      final port = await ref.read(sessionPortProvider.future);
      await port.cancel();
    } on Object {
      // Cancellation is best-effort; the UI returns to idle regardless.
    }
    if (ref.mounted) {
      state = const AsyncData(SessionViewState(phase: SessionPhase.idle));
    }
  }

  void _onEvent(SessionEvent event) {
    if (!ref.mounted) {
      return;
    }
    final current = state.value ?? const SessionViewState();
    switch (event) {
      case SessionLoading():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.loading,
            transcript: current.transcript,
          ),
        );
      case SessionListening():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.listening,
            transcript: current.transcript,
          ),
        );
      case SessionPartialTranscript(:final text):
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.listening,
            transcript: <String>[...current.transcript, text],
          ),
        );
      case SessionReplyReady(:final reply):
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.processing,
            transcript: <String>[...current.transcript, reply.text],
          ),
        );
      case SessionSpeaking():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.speaking,
            transcript: current.transcript,
          ),
        );
      case SessionError(:final reason):
        _fail(reason);
      case SessionDone():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.done,
            transcript: current.transcript,
          ),
        );
    }
  }

  void _fail(String reason) {
    if (!ref.mounted) {
      return;
    }
    final current = state.value ?? const SessionViewState();
    state = AsyncData(
      SessionViewState(
        phase: SessionPhase.error,
        transcript: current.transcript,
        failureCode: reason,
      ),
    );
  }
}

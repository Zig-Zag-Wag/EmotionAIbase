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

/// One transcript turn; [role] disambiguates sender (not index parity).
final class TranscriptEntry {
  const TranscriptEntry({required this.role, required this.text});

  final MessageRole role;
  final String text;
}

/// Immutable snapshot consumed by the session page.
final class SessionViewState {
  const SessionViewState({
    this.phase = SessionPhase.idle,
    this.transcript = const <TranscriptEntry>[],
    this.partial = '',
    this.failureCode,
  });

  final SessionPhase phase;
  final List<TranscriptEntry> transcript;

  /// In-progress partial transcript; **replaces** prior partial, never appended.
  final String partial;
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
  String? _lastCharacterId;
  String _lastUserText = '';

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
    final trimmed = userText.trim();
    _lastCharacterId = characterId;
    _lastUserText = trimmed;
    // Add the user's own message to the transcript so sender attribution and
    // reading order are correct (not inferred from index parity).
    final userEntry = TranscriptEntry(role: MessageRole.user, text: trimmed);
    state = AsyncData(
      SessionViewState(
        phase: SessionPhase.loading,
        transcript: trimmed.isEmpty
            ? const <TranscriptEntry>[]
            : <TranscriptEntry>[userEntry],
      ),
    );
    try {
      final port = await ref.read(sessionPortProvider.future);
      final now = DateTime.now().microsecondsSinceEpoch;
      final stream = port.runSession(
        SessionRequest(
          sessionId: 'session-$now',
          characterId: characterId,
          initialUserText: trimmed,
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

  /// Re-run the last user turn (commonRetry on error).
  Future<void> retry() async {
    final characterId = _lastCharacterId;
    if (characterId == null || _lastUserText.isEmpty) return;
    await start(characterId: characterId, userText: _lastUserText);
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
            partial: current.partial,
          ),
        );
      case SessionListening():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.listening,
            transcript: current.transcript,
            partial: current.partial,
          ),
        );
      case SessionPartialTranscript(:final text):
        // Replace, never append, the in-progress partial.
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.listening,
            transcript: current.transcript,
            partial: text,
          ),
        );
      case SessionReplyReady(:final reply):
        // A committed character turn; clear any partial. Don't re-add user text.
        final characterEntry = TranscriptEntry(
          role: MessageRole.character,
          text: reply.text,
        );
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.processing,
            transcript: <TranscriptEntry>[
              ...current.transcript,
              characterEntry,
            ],
            partial: '',
          ),
        );
      case SessionSpeaking():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.speaking,
            transcript: current.transcript,
            partial: current.partial,
          ),
        );
      case SessionError(:final reason):
        _fail(reason);
      case SessionDone():
        state = AsyncData(
          SessionViewState(
            phase: SessionPhase.done,
            transcript: current.transcript,
            partial: current.partial,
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
        partial: current.partial,
        failureCode: reason,
      ),
    );
  }
}



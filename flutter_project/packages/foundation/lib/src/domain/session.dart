import 'character.dart';
import 'habit_profile.dart';
import 'memory.dart';
import 'voice_profile.dart';

/// Session execution mode: local demo or the full derived-app path.
enum SessionMode {
  demo('demo'),
  full('full');

  const SessionMode(this.wireValue);

  final String wireValue;

  static SessionMode fromWire(String? value) {
    for (final mode in SessionMode.values) {
      if (mode.wireValue == value) {
        return mode;
      }
    }
    return SessionMode.demo;
  }
}

/// Speaker of a message inside a session.
enum MessageRole {
  user('user'),
  character('character');

  const MessageRole(this.wireValue);

  final String wireValue;

  static MessageRole fromWire(String? value) {
    for (final role in MessageRole.values) {
      if (role.wireValue == value) {
        return role;
      }
    }
    return MessageRole.user;
  }
}

/// Immutable session aggregate.
final class Session {
  const Session({
    required this.id,
    required this.characterId,
    required this.startedAt,
    this.endedAt,
    this.turnsCount = 0,
    this.mode = SessionMode.demo,
  });

  final String id;
  final String characterId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int turnsCount;
  final SessionMode mode;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'characterId': characterId,
        'startedAt': startedAt.toIso8601String(),
        if (endedAt != null) 'endedAt': endedAt!.toIso8601String(),
        'turnsCount': turnsCount,
        'mode': mode.wireValue,
      };

  factory Session.fromJson(Map<String, Object?> json) {
    final rawEnd = json['endedAt'] as String?;
    return Session(
      id: json['id'] as String,
      characterId: json['characterId'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: rawEnd == null ? null : DateTime.parse(rawEnd),
      turnsCount: (json['turnsCount'] as num?)?.toInt() ?? 0,
      mode: SessionMode.fromWire(json['mode'] as String?),
    );
  }
}

/// One turn of dialogue.
final class Message {
  const Message({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.contentText,
    this.audioRef,
    required this.timestamp,
  });

  final String id;
  final String sessionId;
  final MessageRole role;
  final String contentText;
  final String? audioRef;
  final DateTime timestamp;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'sessionId': sessionId,
        'role': role.wireValue,
        'contentText': contentText,
        if (audioRef != null) 'audioRef': audioRef,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Message.fromJson(Map<String, Object?> json) {
    return Message(
      id: json['id'] as String,
      sessionId: json['sessionId'] as String,
      role: MessageRole.fromWire(json['role'] as String?),
      contentText: json['contentText'] as String,
      audioRef: json['audioRef'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Input for a voice interaction session.
final class SessionRequest {
  const SessionRequest({
    required this.sessionId,
    required this.characterId,
    this.locale,
    this.mode = SessionMode.demo,
    this.initialUserText,
  });

  final String sessionId;
  final String characterId;
  final String? locale;
  final SessionMode mode;

  /// Text fallback used by the scripted local path when no ASR is available.
  final String? initialUserText;
}

/// Events emitted by the audio input port.
sealed class RecognitionEvent {
  const RecognitionEvent();
}

final class RecognitionPartial extends RecognitionEvent {
  const RecognitionPartial(this.text);
  final String text;
}

final class RecognitionFinal extends RecognitionEvent {
  const RecognitionFinal(this.text);
  final String text;
}

final class RecognitionFailure extends RecognitionEvent {
  const RecognitionFailure(this.reason);
  final String reason;
}

/// Immutable inputs passed to an interaction strategy.
final class DialogueContext {
  const DialogueContext({
    required this.sessionId,
    required this.characterId,
    required this.userText,
    this.character,
    this.habits,
    this.recalledMemories = const <MemoryItem>[],
    this.locale,
  });

  final String sessionId;
  final String characterId;
  final String userText;
  final CharacterCard? character;
  final HabitProfile? habits;
  final List<MemoryItem> recalledMemories;
  final String? locale;
}

/// Request consumed by the reply generator port.
final class DialogueRequest {
  const DialogueRequest({
    required this.sessionId,
    required this.characterId,
    required this.userText,
    required this.toneId,
    this.character,
    this.habits,
    this.recalledMemories = const <MemoryItem>[],
    this.locale,
  });

  final String sessionId;
  final String characterId;
  final String userText;
  final String toneId;
  final CharacterCard? character;
  final HabitProfile? habits;
  final List<MemoryItem> recalledMemories;
  final String? locale;
}

/// Text reply returned by the reply generator port.
final class DialogueReply {
  const DialogueReply({
    required this.text,
    this.characterId,
    this.toneId,
  });

  final String text;
  final String? characterId;
  final String? toneId;
}

/// Events emitted by a voice interaction session (state machine from architecture §5.4).
sealed class SessionEvent {
  const SessionEvent();
}

final class SessionLoading extends SessionEvent {
  const SessionLoading();
}

final class SessionListening extends SessionEvent {
  const SessionListening();
}

final class SessionPartialTranscript extends SessionEvent {
  const SessionPartialTranscript(this.text);
  final String text;
}

final class SessionReplyReady extends SessionEvent {
  const SessionReplyReady(this.reply);
  final DialogueReply reply;
}

final class SessionSpeaking extends SessionEvent {
  const SessionSpeaking(this.utterance);
  final VoiceUtterance utterance;
}

final class SessionError extends SessionEvent {
  const SessionError(this.reason);
  final String reason;
}

final class SessionDone extends SessionEvent {
  const SessionDone(this.session);
  final Session session;
}

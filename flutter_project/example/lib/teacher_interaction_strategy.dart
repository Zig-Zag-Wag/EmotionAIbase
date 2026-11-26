import 'package:foundation/foundation.dart';

/// Teaching-style strategy: rewrites the request, not the foundation ports.
final class TeacherInteractionStrategy implements InteractionStrategy {
  const TeacherInteractionStrategy();

  static const String marker = '[teaching-mode] ';

  @override
  DialogueRequest buildRequest(DialogueContext context) {
    return DialogueRequest(
      sessionId: context.sessionId,
      characterId: context.characterId,
      userText: '$marker${context.userText}',
      toneId: 'calm',
      character: context.character,
      habits: context.habits,
      recalledMemories: context.recalledMemories,
      locale: context.locale,
    );
  }
}

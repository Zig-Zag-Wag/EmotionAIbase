import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teacher_example/teacher_adapters.dart';
import 'package:teacher_example/teacher_interaction_strategy.dart';
import 'package:teacher_example/teacher_persona.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('teacher strategy injects teaching mode without changing foundation', () {
    const strategy = TeacherInteractionStrategy();
    final request = strategy.buildRequest(
      DialogueContext(
        sessionId: 's1',
        characterId: TeacherPersona.id,
        userText: 'why is the sky blue?',
        character: TeacherPersona.card(),
        habits: TeacherPersona.habits(),
      ),
    );

    expect(request.userText, startsWith(TeacherInteractionStrategy.marker));
    expect(request.userText, contains('why is the sky blue?'));
    expect(request.toneId, 'calm');
    expect(request.habits, isNotNull);
  });

  test('teacher persona uses the teacher preset and extension fields', () {
    final card = TeacherPersona.card();
    expect(card.personaType, PersonaType.teacher);
    expect(card.type, CharacterType.preset);
    expect(card.extendedFields?['teaching_style'], 'socratic');
  });

  test('teacher adapter bundle overrides only the interaction strategy', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final adapters = await TeacherAdapters.create();
    await adapters.characters.upsert(TeacherPersona.card());

    expect(adapters.interactionStrategy, isA<TeacherInteractionStrategy>());
    expect(adapters.timbre, isA<TimbrePort>());
    expect(adapters.replyGenerator, isA<ReplyGeneratorPort>());
    expect((await adapters.characters.getById(TeacherPersona.id))?.name, 'Mentor');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teacher_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('teacher example boots with the teacher preset', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const TeacherExampleApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Mentor'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}

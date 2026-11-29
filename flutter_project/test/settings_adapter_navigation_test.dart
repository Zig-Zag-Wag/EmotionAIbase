import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:reference/main.dart';
import 'package:reference/providers/providers.dart';
import 'package:reference/services/seed_data.dart';

import 'support/test_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adapter card settings opens settings on narrow phone width in dark theme', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = TestStorage();
    await SeedData.seedIfEmpty(storage);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWith((Ref ref) async => storage),
          adapterBundleProvider.overrideWith(
            (Ref ref) async => LocalAdapters(storage),
          ),
        ],
        child: const ReferenceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithIcon(IconButton, Icons.settings_outlined).first);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Adapter mode'), findsOneWidget);
  });
}



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:reference/app/navigation.dart';
import 'package:reference/app/router.dart';
import 'package:reference/main.dart';
import 'package:reference/providers/providers.dart';
import 'package:reference/services/seed_data.dart';

import 'support/test_storage.dart';

const List<String> routes = <String>[
  AppRoutes.overview,
  AppRoutes.characterList,
  AppRoutes.characterEditorCreate,
  AppRoutes.voiceToneSettings,
  AppRoutes.habitSettings,
  AppRoutes.memorySpace,
  AppRoutes.unlockManagement,
  AppRoutes.settings,
  AppRoutes.extensionGuide,
  '/session/preset-lover',
  AppRoutes.notFound,
];

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 800);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final storage = TestStorage();
  await SeedData.seedIfEmpty(storage);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWith((Ref ref) async => storage),
        adapterBundleProvider.overrideWith((Ref ref) async => LocalAdapters(storage)),
      ],
      child: const ReferenceApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> scanRoute(WidgetTester tester, String route) async {
  appRouter.go(route);
  await tester.pumpAndSettle();
  Object? error;
  while (true) {
    final e = tester.takeException();
    if (e == null) break;
    error ??= e;
  }
  expect(error, isNull, reason: '$route @320dp + textScale 2.0');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final route in routes) {
    testWidgets('$route @320dp + textScale 2.0 has no layout errors', (WidgetTester tester) async {
      await pumpApp(tester);
      await scanRoute(tester, route);
    });
  }
}

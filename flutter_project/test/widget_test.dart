import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:reference/app/navigation.dart';
import 'package:reference/app/router.dart';
import 'package:reference/app/theme.dart';
import 'package:reference/l10n/generated/app_localizations.dart';
import 'package:reference/main.dart';
import 'package:reference/providers/providers.dart';
import 'package:reference/services/seed_data.dart';
import 'package:reference/shared/widgets/app_state_view.dart';

import 'support/test_storage.dart';

Future<TestStorage> seededStorage() async {
  final storage = TestStorage();
  await SeedData.seedIfEmpty(storage);
  return storage;
}

Widget wrapWithLocalizations(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('overview renders eight capabilities and the local adapter chip', (
    WidgetTester tester,
  ) async {
    final storage = await seededStorage();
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

    expect(find.text('Capability Overview'), findsOneWidget);
    expect(find.text('Local (no key needed)'), findsWidgets);
    expect(find.text('Voice Session'), findsWidgets);
    expect(find.text('Memory Space Unlock'), findsOneWidget);
  });

  testWidgets('routes match and deep links have a 404 fallback (G1)', (
    WidgetTester tester,
  ) async {
    final storage = await seededStorage();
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

    appRouter.go(AppRoutes.characterList);
    await tester.pumpAndSettle();
    expect(find.text('Characters'), findsOneWidget);

    appRouter.go(AppRoutes.characterEditorCreate);
    await tester.pumpAndSettle();
    expect(find.text('New Character'), findsOneWidget);

    appRouter.go(AppRoutes.voiceToneSettings);
    await tester.pumpAndSettle();
    expect(find.text('Voice & Tone'), findsOneWidget);

    appRouter.go('/no-such-route');
    await tester.pumpAndSettle();
    expect(find.text('Page Not Found'), findsOneWidget);
  });

  testWidgets('404 back button returns through the router stack (G2)', (
    WidgetTester tester,
  ) async {
    final storage = await seededStorage();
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

    appRouter.go('/no-such-route');
    await tester.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Capability Overview'), findsOneWidget);
  });

  testWidgets('AppStateView renders loading, empty and error states (G4)', (
    WidgetTester tester,
  ) async {
    Future<void> pumpState(AsyncValue<List<int>> value) async {
      await tester.pumpWidget(
        wrapWithLocalizations(
          AppStateView<List<int>>(
            value: value,
            isEmpty: (data) => data.isEmpty,
            emptyMessage: 'Nothing here yet',
            errorMessage: 'Broken',
            builder: (data) => Text('count ${data.length}'),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpState(const AsyncLoading<List<int>>());
    expect(find.text('Loading...'), findsOneWidget);

    await pumpState(const AsyncData<List<int>>(<int>[]));
    expect(find.text('Nothing here yet'), findsOneWidget);

    await pumpState(
      AsyncError<List<int>>(StateError('x'), StackTrace.empty),
    );
    expect(find.text('Broken'), findsOneWidget);
  });

  testWidgets('no-key session demo: text fallback produces a scripted reply', (
    WidgetTester tester,
  ) async {
    final storage = await seededStorage();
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

    appRouter.go('/session/preset-lover');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'hello');
    await tester.tap(find.text('Send'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.textContaining('Xiaoyu: hello'), findsWidgets);
  });
}

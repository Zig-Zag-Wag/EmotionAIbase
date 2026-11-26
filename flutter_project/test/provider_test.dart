import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:reference/providers/providers.dart';
import 'package:reference/services/seed_data.dart';

import 'support/test_storage.dart';

void main() {
  ProviderContainer buildContainer(TestStorage storage) {
    final container = ProviderContainer(
      overrides: [
        storageServiceProvider.overrideWith((Ref ref) async => storage),
        adapterBundleProvider.overrideWith(
          (Ref ref) async => LocalAdapters(storage),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('default adapters resolve to local with no key', () async {
    final container = buildContainer(TestStorage());
    final runtime = await container.read(resolvedAdapterProvider.future);

    expect(runtime.mode, AdapterMode.local);
    expect(runtime.status, AdapterStatus.local);
    expect(runtime.bundle, isA<LocalAdapters>());
    expect(runtime.failureCode, isNull);
  });

  test('remote skeleton failure degrades to the local bundle', () async {
    final storage = TestStorage();
    final container = buildContainer(storage);
    await container.read(adapterModeProvider.notifier).setMode(AdapterMode.remote);

    final runtime = await container.read(resolvedAdapterProvider.future);
    expect(runtime.mode, AdapterMode.remote);
    expect(runtime.status, AdapterStatus.degraded);
    expect(runtime.bundle, isA<LocalAdapters>());
    expect(runtime.failureCode, isNotNull);
    expect(
      (await container.read(storageServiceProvider.future))
          .readSetting('adapter_mode'),
      isNotNull,
    );
  });

  test('seeded presets load and unlock status is queryable (C4/C7)', () async {
    final storage = TestStorage();
    await SeedData.seedIfEmpty(storage);
    final container = buildContainer(storage);

    final characters = await container.read(characterListProvider.future);
    expect(characters.length, 3);
    expect(
      characters.map((card) => card.personaType).toSet(),
      <PersonaType>{
        PersonaType.lover,
        PersonaType.caregiver,
        PersonaType.teacher,
      },
    );

    final unlocked = await container.read(
      unlockStatusForProvider(
        const UnlockTarget(
          targetType: UnlockTargetType.character,
          targetId: 'preset-lover',
        ),
      ).future,
    );
    final locked = await container.read(
      unlockStatusForProvider(
        const UnlockTarget(
          targetType: UnlockTargetType.character,
          targetId: 'preset-teacher',
        ),
      ).future,
    );
    expect(unlocked, UnlockStatus.unlocked);
    expect(locked, UnlockStatus.locked);
  });

  test('locale setting has a runtime consumer through localeProvider', () async {
    final storage = TestStorage();
    final container = buildContainer(storage);

    container.read(localeProvider.notifier).useChinese();
    expect(container.read(localeProvider).languageCode, 'zh');

    await container.read(settingsProvider.notifier).setLocale('zh');
    final settings = await container.read(settingsProvider.future);
    expect(settings.locale, 'zh');
  });

  test('character presets can be switched via the active-character notifier',
      () async {
    final storage = TestStorage();
    await SeedData.seedIfEmpty(storage);
    final container = buildContainer(storage);

    container.read(activeCharacterIdProvider.notifier).select('preset-teacher');
    final profile = await container.read(voiceToneProvider.future);
    expect(profile, isNull);

    final memory = await container.read(memoryProvider.future);
    expect(memory, isEmpty);
    expect(
      container.read(activeUnlockTargetProvider).targetId,
      'preset-teacher',
    );
  });
}

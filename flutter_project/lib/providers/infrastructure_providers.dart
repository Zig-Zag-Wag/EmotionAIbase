import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../services/seed_data.dart';
import 'adapter_state.dart';

/// L1 infrastructure: storage engine, seeded with demo content once.
final FutureProvider<StorageService> storageServiceProvider =
    FutureProvider<StorageService>((ref) async {
  final storage = await SharedPreferencesJsonStorage.create();
  await SeedData.seedIfEmpty(storage);
  return storage;
});

/// L1 infrastructure: default adapter bundle; settings can override this.
final FutureProvider<FoundationAdapters> adapterBundleProvider =
    FutureProvider<FoundationAdapters>((ref) async {
  final storage = await ref.watch(storageServiceProvider.future);
  return LocalAdapters(storage);
});

/// L1 infrastructure: real-adapter factory. The baseline skeleton throws on use.
final Provider<FoundationAdapters> remoteAdapterProvider =
    Provider<FoundationAdapters>((ref) => RemoteAdapters());

/// L3 setting: persisted adapter mode.
final AsyncNotifierProvider<AdapterModeNotifier, AdapterMode>
    adapterModeProvider =
    AsyncNotifierProvider<AdapterModeNotifier, AdapterMode>(
  AdapterModeNotifier.new,
);

class AdapterModeNotifier extends AsyncNotifier<AdapterMode> {
  static const String _settingKey = 'adapter_mode';

  @override
  Future<AdapterMode> build() async {
    final storage = await ref.watch(storageServiceProvider.future);
    final setting = await storage.readSetting(_settingKey);
    final raw = setting?['mode'] as String?;
    return raw == 'remote' ? AdapterMode.remote : AdapterMode.local;
  }

  Future<void> setMode(AdapterMode mode) async {
    try {
      final storage = await ref.read(storageServiceProvider.future);
      await storage.writeSetting(
        _settingKey,
        <String, Object?>{'mode': mode.name},
      );
      state = AsyncData(mode);
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}

/// L1/L3 resolution: local by default, remote when valid, local on failure.
final AsyncNotifierProvider<ResolvedAdapterNotifier, AdapterRuntime>
    resolvedAdapterProvider =
    AsyncNotifierProvider<ResolvedAdapterNotifier, AdapterRuntime>(
  ResolvedAdapterNotifier.new,
);

class ResolvedAdapterNotifier extends AsyncNotifier<AdapterRuntime> {
  @override
  Future<AdapterRuntime> build() async {
    final mode = await ref.watch(adapterModeProvider.future);
    final local = await ref.watch(adapterBundleProvider.future);
    if (mode == AdapterMode.local) {
      return AdapterRuntime(
        mode: mode,
        status: AdapterStatus.local,
        bundle: local,
      );
    }
    final remote = ref.read(remoteAdapterProvider);
    try {
      // Derived apps replace the skeleton; probing here lands the fallback
      // contract in the state layer before any page consumes the bundle.
      remote.audioInput;
      return AdapterRuntime(
        mode: mode,
        status: AdapterStatus.remote,
        bundle: remote,
      );
    } on Object catch (error) {
      return AdapterRuntime(
        mode: mode,
        status: AdapterStatus.degraded,
        bundle: local,
        failureCode: error.runtimeType.toString(),
      );
    }
  }
}

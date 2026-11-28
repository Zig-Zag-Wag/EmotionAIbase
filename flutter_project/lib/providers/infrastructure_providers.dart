import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../services/gateway_adapters.dart';
import '../services/gateway_config.dart';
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

/// L1 infrastructure: gateway-backed bundle. An unconfigured gateway throws so
/// the state layer applies the documented local degradation contract.
final FutureProvider<FoundationAdapters> remoteAdapterProvider =
    FutureProvider<FoundationAdapters>((ref) async {
  final config = await ref.watch(gatewayConfigProvider.future);
  if (!config.isConfigured) {
    throw StateError('Gateway base URL is not configured');
  }
  final storage = await ref.watch(storageServiceProvider.future);
  // Bootstrap injects the device ASR port on this bundle. Reuse it so remote
  // mode keeps device speech recognition; otherwise pass null for the default.
  AudioInputPort? audioInput;
  final local = ref.watch(adapterBundleProvider).value;
  if (local is LocalAdapters) {
    audioInput = local.audioInput;
  }
  return GatewayAdapters(
    storage,
    baseUrl: config.baseUrl,
    token: config.token,
    audioInput: audioInput,
  );
});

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
    try {
      final remote = await ref.watch(remoteAdapterProvider.future);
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

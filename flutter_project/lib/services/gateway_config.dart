import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/infrastructure_providers.dart';

const String _gatewaySettingKey = 'gateway_config';

/// Persisted gateway connection settings. An empty [baseUrl] means unconfigured.
final class GatewayConfig {
  const GatewayConfig({this.baseUrl = '', this.token = ''});

  static const GatewayConfig empty = GatewayConfig();

  final String baseUrl;
  final String token;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
        'baseUrl': baseUrl,
        'token': token,
      };

  factory GatewayConfig.fromJson(Map<String, Object?>? json) {
    if (json == null) {
      return const GatewayConfig();
    }
    return GatewayConfig(
      baseUrl: json['baseUrl'] as String? ?? '',
      token: json['token'] as String? ?? '',
    );
  }
}

/// Read-only async view of the persisted gateway config.
final FutureProvider<GatewayConfig> gatewayConfigProvider =
    FutureProvider<GatewayConfig>((ref) async {
  final storage = await ref.watch(storageServiceProvider.future);
  return GatewayConfig.fromJson(await storage.readSetting(_gatewaySettingKey));
});

/// Save side of the gateway config; invalidates the read view after a write.
final AsyncNotifierProvider<GatewayConfigController, GatewayConfig>
    gatewayConfigControllerProvider =
    AsyncNotifierProvider<GatewayConfigController, GatewayConfig>(
  GatewayConfigController.new,
);

class GatewayConfigController extends AsyncNotifier<GatewayConfig> {
  @override
  Future<GatewayConfig> build() async {
    final storage = await ref.watch(storageServiceProvider.future);
    return GatewayConfig.fromJson(await storage.readSetting(_gatewaySettingKey));
  }

  Future<void> save({
    required String baseUrl,
    required String token,
  }) async {
    final config = GatewayConfig(
      baseUrl: baseUrl.trim(),
      token: token.trim(),
    );
    try {
      final storage = await ref.read(storageServiceProvider.future);
      await storage.writeSetting(_gatewaySettingKey, config.toJson());
      ref.invalidate(gatewayConfigProvider);
      state = AsyncData(config);
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}

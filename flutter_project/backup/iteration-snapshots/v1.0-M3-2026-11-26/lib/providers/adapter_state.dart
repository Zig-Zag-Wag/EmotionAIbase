import 'package:foundation/foundation.dart';

/// Adapter selection requested by the user or a derived app.
enum AdapterMode { local, remote }

/// Effective adapter state after the degradation contract is applied.
enum AdapterStatus { local, remote, degraded }

/// Immutable adapter runtime exposed to the state layer and UI.
final class AdapterRuntime {
  const AdapterRuntime({
    required this.mode,
    required this.status,
    required this.bundle,
    this.failureCode,
  });

  final AdapterMode mode;
  final AdapterStatus status;
  final FoundationAdapters bundle;
  final String? failureCode;

  bool get isDegraded => status == AdapterStatus.degraded;
}

/// Baseline settings stored as a JSON document via StorageService.
final class AppSettings {
  const AppSettings({
    this.locale = 'en',
    this.activePersonaPreset,
  });

  final String locale;
  final String? activePersonaPreset;

  Map<String, Object?> toJson() => <String, Object?>{
        'locale': locale,
        if (activePersonaPreset != null)
          'activePersonaPreset': activePersonaPreset,
      };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    return AppSettings(
      locale: json['locale'] as String? ?? 'en',
      activePersonaPreset: json['activePersonaPreset'] as String?,
    );
  }
}

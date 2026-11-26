import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../providers/infrastructure_providers.dart';
import '../services/device_audio_ports.dart';

/// DI seam: local scripted adapters plus optional device TTS/ASR.
/// Plugin failure degrades to text-only; derived apps replace this override.
class BootstrapScope extends StatelessWidget {
  const BootstrapScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        adapterBundleProvider.overrideWith((Ref ref) async {
          final storage = await ref.watch(storageServiceProvider.future);
          return LocalAdapters(
            storage,
            audioInput: DeviceAudioInputPort(),
            audioOutput: DeviceAudioOutputPort(),
          );
        }),
      ],
      child: child,
    );
  }
}

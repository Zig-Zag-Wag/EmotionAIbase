import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../providers/infrastructure_providers.dart';

/// DI seam: default bundle is LocalAdapters; derived apps replace the override.
class BootstrapScope extends StatelessWidget {
  const BootstrapScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        adapterBundleProvider.overrideWith((Ref ref) async {
          final storage = await ref.watch(storageServiceProvider.future);
          return LocalAdapters(storage);
        }),
      ],
      child: child,
    );
  }
}

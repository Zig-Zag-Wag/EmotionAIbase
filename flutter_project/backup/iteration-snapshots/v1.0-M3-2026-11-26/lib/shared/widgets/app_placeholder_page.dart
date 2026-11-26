import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums/app_icons.dart';
import '../../providers/derived_providers.dart';
import '../theme_extensions.dart';
import 'adapter_status_chip.dart';
import 'app_scaffold.dart';

/// Minimal route target for M3; real screens replace it in M4-M9.
class AppPlaceholderPage extends ConsumerWidget {
  const AppPlaceholderPage({
    required this.title,
    required this.icon,
    required this.description,
    this.showBack = true,
    super.key,
  });

  final String title;
  final AppIcons icon;
  final String description;
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    final status = ref.watch(adapterStatusProvider);
    return AppScaffold(
      title: title,
      showBack: showBack,
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.spaceLg),
          child: AdapterStatusChip(status: status),
        ),
      ],
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon.iconData, size: spacing.micButtonSize, color: scheme.primary),
            SizedBox(height: spacing.spaceXl),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: spacing.spaceMd),
            Text(
              context.foundationL10n.commonNotAvailable,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

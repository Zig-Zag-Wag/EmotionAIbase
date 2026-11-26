import 'package:flutter/material.dart';

import '../../providers/adapter_state.dart';
import '../theme_extensions.dart';

/// Local / Remote / Degraded chip reusing existing semantic colors (UIUX §6).
class AdapterStatusChip extends StatelessWidget {
  const AdapterStatusChip({required this.status, super.key});

  final AdapterStatus status;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.foundationColors;
    final l10n = context.foundationL10n;
    final String label;
    final Color background;
    final Color foreground;
    switch (status) {
      case AdapterStatus.local:
        label = l10n.adapterLocal;
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
      case AdapterStatus.remote:
        label = l10n.adapterRemote;
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
      case AdapterStatus.degraded:
        label = l10n.adapterDegraded;
        background = colors.warningContainer;
        foreground = colors.onWarningContainer;
    }
    return Container(
      height: spacing.minTouchTarget,
      padding: EdgeInsets.symmetric(horizontal: spacing.spaceMd),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusPill),
      ),
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

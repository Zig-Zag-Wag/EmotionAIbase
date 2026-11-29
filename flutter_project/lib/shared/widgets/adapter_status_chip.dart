import 'package:flutter/material.dart';

import '../../providers/adapter_state.dart';
import '../theme_extensions.dart';

/// Local / Remote / Degraded chip reusing existing semantic colors (UIUX §6).
///
/// - Local is NOT painted with `primaryContainer` (it would vanish on
///   `primaryContainer` cards); it uses `surface` + an `outlineVariant` border.
/// - Degraded is NOT identical to Remote; `warning`/`onWarning` +
///   `warning` border + text (never color-only) keeps it distinct. We deliberately
///   avoid embedding an extra icon inside `FittedBox`, which breaks
///   `ListTile.trailing` layout.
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
        // F3: don't paint chip with `primaryContainer` (matches `_AdapterCard`).
        background = scheme.surface;
        foreground = scheme.onSurface;
        
      case AdapterStatus.remote:
        label = l10n.adapterRemote;
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
        
      case AdapterStatus.degraded:
        label = l10n.adapterDegraded;
        // F2: distinct from Remote; semantic `warning`, not `tertiaryContainer`.
        background = colors.warning;
        foreground = colors.onWarning;
        
    }
    return Container(
      height: spacing.minTouchTarget,
      padding: EdgeInsets.symmetric(horizontal: spacing.spaceMd),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusPill),
      ),
      // Shrink-wrap: a bare Center would expand to fill all available width,
      // which breaks ListTile.trailing ("trailing widget consumes the entire
      // tile width") and renders a blank page. FittedBox scales down in tight
      // slots (e.g. AppBar actions / trailing) without truncating; do NOT put
      // extra widgets inside FittedBox.
      child: Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}



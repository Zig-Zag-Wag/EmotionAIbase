import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../widgets/app_icon.dart';
import '../theme_extensions.dart';

/// Non-blocking page banner for degradation / network / permission hints.
class AppBanner extends StatelessWidget {
  const AppBanner({
    required this.message,
    this.isWarning = false,
    this.onDismiss,
    this.onAction,
    this.actionLabel,
    super.key,
  });

  final String message;
  final bool isWarning;
  final VoidCallback? onDismiss;

  /// Explicit next-step action (not reusing onDismiss routing).
  final VoidCallback? onAction;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final colors = context.foundationColors;
    final background = isWarning
        ? colors.warningContainer
        : colors.infoContainer;
    final foreground = isWarning
        ? colors.onWarningContainer
        : colors.onInfoContainer;
    return Material(
      color: background,
      child: Semantics(
        // Announce transient degradation/permission hints to assistive tech.
        liveRegion: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.spaceLg,
            vertical: spacing.spaceSm,
          ),
          child: Row(
            children: <Widget>[
              AppIcon(icon: AppIcons.info, color: foreground),
              SizedBox(width: spacing.spaceSm),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
              if (onDismiss != null)
                SizedBox(
                  width: spacing.iconButtonSize,
                  height: spacing.iconButtonSize,
                  child: IconButton(
                    icon: AppIcon(icon: AppIcons.close, color: foreground),
                    tooltip: context.foundationL10n.commonClose,
                    onPressed: onDismiss,
                  ),
                ),
              if (onAction != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(
                    actionLabel ?? context.foundationL10n.commonRetry,
                    style: TextStyle(color: foreground),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}




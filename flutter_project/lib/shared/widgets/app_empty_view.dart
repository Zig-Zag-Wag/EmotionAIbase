import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../widgets/app_icon.dart';
import '../theme_extensions.dart';

/// Guiding empty state with one primary action (UIUX §5.1).
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(
              icon: AppIcons.inbox,
              size: spacing.micButtonSize,
              color: scheme.primary,
            ),
            SizedBox(height: spacing.spaceLg),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (onAction != null && actionLabel != null) ...<Widget>[
              SizedBox(height: spacing.spaceXl),
              SizedBox(
                height: spacing.buttonHeight,
                child: FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

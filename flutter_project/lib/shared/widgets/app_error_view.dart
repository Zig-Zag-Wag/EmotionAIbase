import 'package:flutter/material.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../widgets/app_icon.dart';
import '../theme_extensions.dart';

/// Understandable error state with retry / back actions (UIUX §5.1).
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.message,
    this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback? onRetry;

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
              icon: AppIcons.error,
              size: spacing.micButtonSize,
              color: scheme.error,
            ),
            SizedBox(height: spacing.spaceLg),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: spacing.spaceXl),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (onRetry != null)
                  SizedBox(
                    height: spacing.buttonHeight,
                    child: FilledButton(onPressed: onRetry, child: Text(context.foundationL10n.commonRetry)),
                  ),
                SizedBox(width: spacing.spaceMd),
                SizedBox(
                  height: spacing.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => appBack(context),
                    child: Text(context.foundationL10n.commonBack),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

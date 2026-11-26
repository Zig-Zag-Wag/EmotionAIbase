import 'package:flutter/material.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../widgets/app_icon.dart';

/// /404 fallback with a clear way back; never a dead end.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    return AppScaffold(
      title: context.foundationL10n.pageNotFound,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: spacing.micButtonSize,
              height: spacing.micButtonSize,
              child: AppIcon(icon: AppIcons.notFound, size: spacing.micButtonSize, color: scheme.primary),
            ),
            SizedBox(height: spacing.spaceLg),
            Text(
              context.foundationL10n.fallbackNotFoundTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: spacing.spaceSm),
            Text(
              context.foundationL10n.fallbackNotFoundMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: spacing.spaceXl),
            SizedBox(
              height: spacing.buttonHeight,
              child: FilledButton(
                onPressed: () => appBack(context),
                child: Text(context.foundationL10n.commonBack),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

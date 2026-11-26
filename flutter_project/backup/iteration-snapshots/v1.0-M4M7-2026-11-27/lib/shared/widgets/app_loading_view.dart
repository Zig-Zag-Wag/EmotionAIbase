import 'package:flutter/material.dart';

import '../theme_extensions.dart';

/// Standard loading state (UIUX §5.1).
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(height: spacing.spaceLg),
          Text(
            context.foundationL10n.fallbackLoading,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

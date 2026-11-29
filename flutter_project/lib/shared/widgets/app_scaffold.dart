import 'package:flutter/material.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../widgets/app_icon.dart';
import '../theme_extensions.dart';

/// Common page shell: AppBar + back handling + PopScope (no hardcoded targets).
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    this.actions,
    this.showBack = true,
    this.bottom,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? bottom;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          leading: showBack
              ? SizedBox(
                  width: spacing.iconButtonSize,
                  height: spacing.iconButtonSize,
                  child: IconButton(
                    icon: const AppIcon(icon: AppIcons.back),
                    tooltip: context.foundationL10n.commonBack,
                    onPressed: () => appBack(context),
                  ),
                )
              : null,
          actions: actions,
        ),
        body: SafeArea(child: body),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottom,
      ),
    );
  }
}

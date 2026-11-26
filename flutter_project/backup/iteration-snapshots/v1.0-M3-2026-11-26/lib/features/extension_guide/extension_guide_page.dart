import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Derived-app guide route; full content arrives in M8.
class ExtensionGuidePage extends StatelessWidget {
  const ExtensionGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageExtensionGuide,
      icon: AppIcons.guide,
      description: context.foundationL10n.commonAppName,
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Capability overview; becomes the real dashboard in M4.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageOverview,
      icon: AppIcons.overview,
      description: context.foundationL10n.commonAppName,
      showBack: false,
    );
  }
}

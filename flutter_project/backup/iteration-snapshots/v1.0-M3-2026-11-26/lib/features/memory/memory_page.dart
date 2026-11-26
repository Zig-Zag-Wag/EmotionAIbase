import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Memory space route (C3 + C8); views and export arrive in M6.
class MemoryPage extends StatelessWidget {
  const MemoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageMemory,
      icon: AppIcons.memory,
      description: context.foundationL10n.capabilityMemory,
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Unlock management route (C7 / C8); demo condition switch arrives in M7.
class UnlockManagementPage extends StatelessWidget {
  const UnlockManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageUnlocks,
      icon: AppIcons.unlocks,
      description: context.foundationL10n.capabilityCharacterUnlock,
    );
  }
}

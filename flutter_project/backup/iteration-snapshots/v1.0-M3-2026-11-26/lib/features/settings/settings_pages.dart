import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Timbre (C2) + tone (C5) settings route.
class VoiceToneSettingsPage extends StatelessWidget {
  const VoiceToneSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageVoiceTone,
      icon: AppIcons.settings,
      description: context.foundationL10n.capabilityTone,
    );
  }
}

/// Character habits + user preference habits route (C6).
class HabitSettingsPage extends StatelessWidget {
  const HabitSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageHabits,
      icon: AppIcons.settings,
      description: context.foundationL10n.capabilityHabits,
    );
  }
}

/// Settings route with adapter switch (M7).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageSettings,
      icon: AppIcons.settings,
      description: context.foundationL10n.adapterLocal,
    );
  }
}

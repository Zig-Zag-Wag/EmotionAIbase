import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Voice session route; mic toggle and text fallback are added in M5.
class SessionPage extends StatelessWidget {
  const SessionPage({required this.characterId, super.key});

  final String characterId;

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageSession,
      icon: AppIcons.session,
      description: '${context.foundationL10n.capabilityVoiceSession} - $characterId',
    );
  }
}

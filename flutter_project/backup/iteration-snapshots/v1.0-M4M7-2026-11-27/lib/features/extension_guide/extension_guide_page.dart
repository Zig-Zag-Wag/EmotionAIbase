import 'package:flutter/material.dart';

import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';

/// Developer-facing guide: ports, stable seams and persona derivation steps.
class ExtensionGuidePage extends StatelessWidget {
  const ExtensionGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    return AppScaffold(
      title: l10n.pageExtensionGuide,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.guideHero, style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: spacing.spaceXl),
            _Section(
              title: l10n.guideDelivery,
              body: 'packages/foundation (domain + ports + adapters)\n'
                  'lib/ (runnable reference app)',
            ),
            _Section(
              title: l10n.guidePortMap,
              body: 'C1 VoiceInteraction / AudioInput / AudioOutput / ReplyGenerator\n'
                  'C2 TimbrePort   C3 MemoryPort   C4 CharacterPort\n'
                  'C5 TonePort     C6 HabitPort    C7/C8 UnlockPolicyPort\n'
                  'InteractionStrategy + FoundationAdapters bundle',
            ),
            _Section(
              title: l10n.guideStable,
              body: 'personaType + extendedFields\n'
                  'Theme / screens / InteractionStrategy\n'
                  'Tone, habit values, real adapters, unlock conditions',
            ),
            _Section(
              title: l10n.guideUnstable,
              body: 'Port method signatures, five memory categories + spaceId,\n'
                  'unlock status semantics, StorageService contract, entity ids',
            ),
            _Section(
              title: l10n.guideSteps,
              body: '1. Configure a persona preset + six-element card\n'
                  '2. Pick an InteractionStrategy\n'
                  '3. Replace ThemeData / screens\n'
                  '4. Inject unlock conditions (billing stays in derived apps)',
            ),
            _Section(
              title: l10n.guidePersonas,
              body: '${l10n.personaLover}: intimate tone + catchphrases\n'
                  '${l10n.personaCaregiver}: caring tone + task strategy\n'
                  '${l10n.personaTeacher}: explanatory tone + teaching strategy\n'
                  '${l10n.personaFriend}: empathic tone + companion strategy',
            ),
            _Section(
              title: l10n.guideEntry,
              body: "import 'package:foundation/foundation.dart';",
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: spacing.spaceSm),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

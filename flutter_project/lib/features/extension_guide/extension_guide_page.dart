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
            _Section(title: l10n.guideDelivery, body: l10n.guideDeliveryBody),
            _Section(title: l10n.guidePortMap, body: l10n.guidePortMapBody),
            _Section(title: l10n.guideStable, body: l10n.guideStableBody),
            _Section(title: l10n.guideUnstable, body: l10n.guideUnstableBody),
            _Section(title: l10n.guideSteps, body: l10n.guideStepsBody),
            _Section(title: l10n.guideDerivation, body: l10n.guideDerivationBody),
            _Section(title: l10n.guidePersonas, body: l10n.guidePersonasBody),
            _Section(title: l10n.guidePackage, body: l10n.guidePackageBody),
            _Section(title: l10n.guideEntry, body: l10n.guideEntryBody),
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

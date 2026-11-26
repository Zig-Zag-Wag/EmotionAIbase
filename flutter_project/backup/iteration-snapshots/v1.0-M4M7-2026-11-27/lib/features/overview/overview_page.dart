import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/adapter_status_chip.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../widgets/app_icon.dart';
import 'capability_tile.dart';

/// Capability overview: eight entries plus the active adapter status.
class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.foundationL10n;
    final status = ref.watch(adapterStatusProvider);
    final entries = <CapabilityEntry>[
      CapabilityEntry(
        icon: AppIcons.session,
        title: l10n.capabilityVoiceSession,
        description: l10n.capDescVoice,
        route: AppRoutes.characterList,
      ),
      CapabilityEntry(
        icon: AppIcons.settings,
        title: l10n.capabilityTimbre,
        description: l10n.capDescTimbre,
        route: AppRoutes.voiceToneSettings,
      ),
      CapabilityEntry(
        icon: AppIcons.memory,
        title: l10n.capabilityMemory,
        description: l10n.capDescMemory,
        route: AppRoutes.memorySpace,
      ),
      CapabilityEntry(
        icon: AppIcons.characters,
        title: l10n.capabilityCharacter,
        description: l10n.capDescCharacter,
        route: AppRoutes.characterList,
      ),
      CapabilityEntry(
        icon: AppIcons.settings,
        title: l10n.capabilityTone,
        description: l10n.capDescTone,
        route: AppRoutes.voiceToneSettings,
      ),
      CapabilityEntry(
        icon: AppIcons.guide,
        title: l10n.capabilityHabits,
        description: l10n.capDescHabits,
        route: AppRoutes.habitSettings,
      ),
      CapabilityEntry(
        icon: AppIcons.unlocks,
        title: l10n.capabilityCharacterUnlock,
        description: l10n.capDescCharacterUnlock,
        route: AppRoutes.unlockManagement,
      ),
      CapabilityEntry(
        icon: AppIcons.unlocks,
        title: l10n.capabilityMemoryUnlock,
        description: l10n.capDescMemoryUnlock,
        route: AppRoutes.unlockManagement,
      ),
    ];
    return AppScaffold(
      title: l10n.pageOverview,
      showBack: false,
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.foundationSpacing.spaceLg),
          child: AdapterStatusChip(status: status),
        ),
      ],
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(context.foundationSpacing.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(l10n.overviewHeroTitle, style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(height: context.foundationSpacing.spaceXs),
              Text(l10n.overviewHeroSubtitle, style: Theme.of(context).textTheme.bodyMedium),
              SizedBox(height: context.foundationSpacing.spaceLg),
              _AdapterCard(status: status),
              SizedBox(height: context.foundationSpacing.spaceXl),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final columns = constraints.maxWidth >= 600 ? 4 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: context.foundationSpacing.spaceMd,
                      mainAxisSpacing: context.foundationSpacing.spaceMd,
                      childAspectRatio: 1.25,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (BuildContext context, int index) =>
                        CapabilityTile(entry: entries[index]),
                  );
                },
              ),
              SizedBox(height: context.foundationSpacing.spaceXl),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.extensionGuide),
                icon: const AppIcon(icon: AppIcons.guide),
                label: Text(l10n.overviewGuideLink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdapterCard extends StatelessWidget {
  const _AdapterCard({required this.status});

  final AdapterStatus status;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: EdgeInsets.all(spacing.spaceLg),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.foundationL10n.overviewAdapterCard,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  SizedBox(height: spacing.spaceSm),
                  AdapterStatusChip(status: status),
                ],
              ),
            ),
            SizedBox(
              width: spacing.iconButtonSize,
              height: spacing.iconButtonSize,
              child: IconButton(
                icon: const AppIcon(icon: AppIcons.settings),
                tooltip: context.foundationL10n.pageSettings,
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

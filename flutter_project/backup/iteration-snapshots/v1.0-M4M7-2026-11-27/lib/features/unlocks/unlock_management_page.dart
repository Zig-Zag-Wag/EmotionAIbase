import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_state_view.dart';
import '../../widgets/app_icon.dart';

/// Unlock management: mechanism-only demo of locked -> evaluating -> unlocked.
class UnlockManagementPage extends ConsumerStatefulWidget {
  const UnlockManagementPage({super.key});

  @override
  ConsumerState<UnlockManagementPage> createState() => _UnlockManagementPageState();
}

class _UnlockManagementPageState extends ConsumerState<UnlockManagementPage> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final characters = ref.watch(characterListProvider);
    final spaces = ref.watch(demoMemorySpacesProvider);
    return AppScaffold(
      title: l10n.pageUnlocks,
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(spacing.spaceLg),
            child: Text(l10n.ulNoPaywallHint, style: Theme.of(context).textTheme.bodySmall),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.spaceLg),
            child: SegmentedButton<int>(
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(value: 0, label: Text(l10n.ulCharacters)),
                ButtonSegment<int>(value: 1, label: Text(l10n.ulSpaces)),
              ],
              selected: <int>{_segment},
              onSelectionChanged: (Set<int> selection) =>
                  setState(() => _segment = selection.first),
            ),
          ),
          SizedBox(height: spacing.spaceMd),
          Expanded(
            child: _segment == 0
                ? AppStateView<List<CharacterCard>>(
                    value: characters,
                    isEmpty: (List<CharacterCard> data) => data.isEmpty,
                    emptyMessage: l10n.fallbackEmptyCharacters,
                    builder: (List<CharacterCard> data) => ListView.separated(
                      padding: EdgeInsets.all(spacing.spaceLg),
                      itemCount: data.length,
                      separatorBuilder: (_, _) => SizedBox(height: spacing.spaceXs),
                      itemBuilder: (BuildContext context, int index) {
                        final card = data[index];
                        final target = UnlockTarget(
                          targetType: UnlockTargetType.character,
                          targetId: card.id,
                        );
                        return _UnlockTargetTile(
                          target: target,
                          title: '${card.name} (${l10n.ulTargetCharacter})',
                          onOpen: () => _openDetail(target),
                        );
                      },
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(spacing.spaceLg),
                    itemCount: spaces.length,
                    separatorBuilder: (_, _) => SizedBox(height: spacing.spaceXs),
                    itemBuilder: (BuildContext context, int index) {
                      final space = spaces[index];
                      final target = UnlockTarget(
                        targetType: UnlockTargetType.memorySpace,
                        targetId: space.id,
                      );
                      return _UnlockTargetTile(
                        target: target,
                        title: '${space.name} (${l10n.ulTargetSpace})',
                        onOpen: () => _openDetail(target),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDetail(UnlockTarget target) async {
    ref.read(unlockTargetOverrideProvider.notifier).select(target);
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) => const _UnlockDetailSheet(),
    );
  }
}

class _UnlockTargetTile extends ConsumerWidget {
  const _UnlockTargetTile({
    required this.target,
    required this.title,
    required this.onOpen,
  });

  final UnlockTarget target;
  final String title;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final status = ref.watch(unlockStatusForProvider(target)).value;
    return Card(
      child: ListTile(
        minTileHeight: spacing.listRowHeight,
        title: Text(title),
        subtitle: Text(
          status == UnlockStatus.unlocked
              ? l10n.ulConditionAlwaysUnlocked
              : l10n.ulConditionAlwaysLocked,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(l10n.unlockStatusName(status ?? UnlockStatus.locked)),
            SizedBox(
              width: spacing.iconButtonSize,
              height: spacing.iconButtonSize,
              child: IconButton(
                icon: const AppIcon(icon: AppIcons.chevronRight),
                tooltip: l10n.ulDetail,
                onPressed: onOpen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnlockDetailSheet extends ConsumerWidget {
  const _UnlockDetailSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final decisionAsync = ref.watch(unlockProvider);
    return Padding(
      padding: EdgeInsets.all(spacing.spaceLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.ulDetail, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: spacing.spaceMd),
          Text(
            l10n.unlockStatusName(decisionAsync.value?.status ?? UnlockStatus.locked),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: spacing.spaceSm),
          Text('locked → evaluating → unlocked', style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: spacing.spaceLg),
          Text(l10n.ulDemoToggle, style: Theme.of(context).textTheme.titleSmall),
          SizedBox(height: spacing.spaceSm),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref
                      .read(unlockProvider.notifier)
                      .evaluate(const AlwaysLockedCondition()),
                  child: Text(l10n.ulDemoUnsatisfied),
                ),
              ),
              SizedBox(width: spacing.spaceSm),
              Expanded(
                child: FilledButton(
                  onPressed: () => ref
                      .read(unlockProvider.notifier)
                      .evaluate(const AlwaysUnlockedCondition()),
                  child: Text(l10n.ulDemoSatisfied),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.spaceMd),
          Text(l10n.ulNoPaywallHint, style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: spacing.spaceSm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.pop(),
              child: Text(l10n.commonClose),
            ),
          ),
        ],
      ),
    );
  }
}

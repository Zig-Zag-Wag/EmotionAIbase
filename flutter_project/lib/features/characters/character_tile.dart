import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../widgets/app_icon.dart';

/// One character row: persona, lock badge and navigation into a session.
class CharacterTile extends ConsumerWidget {
  const CharacterTile({required this.card, this.onDelete, super.key});

  final CharacterCard card;

  /// Non-gesture delete entry (not swipe-only). When null, no delete is shown.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    final target = UnlockTarget(
      targetType: UnlockTargetType.character,
      targetId: card.id,
    );
    final statusAsync = ref.watch(unlockStatusForProvider(target));
    final unlocked = statusAsync.value == UnlockStatus.unlocked;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        minTileHeight: spacing.listRowHeight,
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Text(
            card.name.isEmpty ? '?' : card.name.characters.first.toUpperCase(),
            style: TextStyle(color: scheme.onPrimaryContainer),
          ),
        ),
        title: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                card.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            _Badge(label: l10n.personaName(card.personaType)),
            SizedBox(width: spacing.spaceXs),
            if (!unlocked) _Badge(label: l10n.charLocked, warning: true),
          ],
        ),
        subtitle: Text(
          '${card.personality} · ${l10n.capabilityTone}: ${card.toneRef}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing.spaceXs,
          children: <Widget>[
            // Edit existing card -> /characters/:id/edit (route was otherwise unreachable).
            IconButton(
              icon: const AppIcon(icon: AppIcons.edit),
              tooltip: l10n.commonEdit,
              onPressed: () => context.push(
                AppRoutes.characterEditor.replaceFirst(':id', card.id),
              ),
            ),
            // Non-gesture delete alternative (not swipe-only); RTL-safe.
            if (onDelete != null)
              PopupMenuButton<String>(
                tooltip: l10n.commonDelete,
                icon: AppIcon(icon: AppIcons.delete, color: scheme.error),
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: <Widget>[
                        AppIcon(
                          icon: AppIcons.delete,
                          color: scheme.error,
                          size: spacing.spaceLg,
                        ),
                        SizedBox(width: spacing.spaceSm),
                        Text(
                          l10n.commonDelete,
                          style: TextStyle(color: scheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
                onSelected: (String value) {
                  if (value == 'delete') {
                    onDelete!.call();
                  }
                },
              ),
            SizedBox(
              width: spacing.iconButtonSize,
              height: spacing.iconButtonSize,
              child: IconButton(
                icon: AppIcon(
                  icon: unlocked ? AppIcons.forwardArrow : AppIcons.lock,
                ),
                tooltip: unlocked ? l10n.charEnter : l10n.fallbackUnlockLocked,
                onPressed: () {
                  if (unlocked) {
                    ref
                        .read(activeCharacterIdProvider.notifier)
                        .select(card.id);
                    context.push(
                      AppRoutes.voiceSession.replaceFirst(
                        ':characterId',
                        card.id,
                      ),
                    );
                  } else {
                    ref
                        .read(unlockTargetOverrideProvider.notifier)
                        .select(target);
                    context.push(AppRoutes.unlockManagement);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.warning = false});

  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.foundationColors;
    final background = warning
        ? colors.warningContainer
        : scheme.secondaryContainer;
    final foreground = warning
        ? colors.onWarningContainer
        : scheme.onSecondaryContainer;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.spaceSm,
        vertical: spacing.spaceXs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusPill),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}

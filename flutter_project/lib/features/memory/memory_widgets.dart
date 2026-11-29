import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../widgets/app_icon.dart';

/// Space tabs: default space plus a locked demo space.
class SpaceTabs extends StatelessWidget {
  const SpaceTabs({
    required this.spaces,
    required this.activeId,
    required this.onSelect,
    super.key,
  });

  final List<MemorySpace> spaces;
  final String activeId;
  final void Function(String id) onSelect;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return SizedBox(
      height: spacing.listRowHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: spacing.spaceLg),
        children: spaces
            .map(
              (space) => Padding(
                padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
                child: FilterChip(
                  avatar: space.unlockConditionRef != null
                      ? const AppIcon(icon: AppIcons.lock, size: 16)
                      : null,
                  label: Text(
                    space.id == 'default'
                        ? context.foundationL10n.memSpaceDefault
                        : context.foundationL10n.memSpaceIntimate,
                  ),
                  selected: activeId == space.id,
                  onSelected: (_) => onSelect(space.id),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Five-category filter (fixed contract) plus an "all" chip.
class MemoryFilterRow extends StatelessWidget {
  const MemoryFilterRow({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final MemoryCategory? selected;
  final void Function(MemoryCategory? value) onSelect;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return SizedBox(
      height: spacing.listRowHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: spacing.spaceLg),
        children: <Widget>[
          Padding(
            padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
            child: FilterChip(
              label: Text(l10n.memFilterAll),
              selected: selected == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          ...MemoryCategory.values
              .map(
                (category) => Padding(
                  padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
                  child: FilterChip(
                    label: Text(l10n.memoryCategoryName(category)),
                    selected: selected == category,
                    onSelected: (_) => onSelect(category),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// One memory tile with category, status, source and correction actions.
class MemoryItemTile extends StatelessWidget {
  const MemoryItemTile({
    required this.item,
    required this.onMarkOutdated,
    required this.onSelfCorrect,
    super.key,
  });

  final MemoryItem item;
  final VoidCallback onMarkOutdated;
  final VoidCallback onSelfCorrect;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    final colors = context.foundationColors;
    final statusColor = item.status == MemoryStatus.active
        ? Theme.of(context).colorScheme.primary
        : colors.warning;
    return Card(
      child: ListTile(
        minTileHeight: spacing.listRowHeight,
        title: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${l10n.memoryCategoryName(item.category)} · ${item.content}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${l10n.memSource}: ${item.sourceSessionId} · ${l10n.memoryStatusName(item.status)}',
          style: TextStyle(color: statusColor),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: l10n.commonEdit,
          onSelected: (String value) {
            if (value == 'outdated') {
              onMarkOutdated();
            } else if (value == 'correct') {
              onSelfCorrect();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(value: 'outdated', child: Text(l10n.memMarkOutdated)),
            PopupMenuItem<String>(value: 'correct', child: Text(l10n.memSelfCorrect)),
          ],
        ),
      ),
    );
  }
}

/// Export scope sheet: produces a JSON string, never writes a file.
class MemoryExportSheet extends StatelessWidget {
  const MemoryExportSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return Padding(
      padding: EdgeInsets.all(spacing.spaceLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.memExportSheet, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: spacing.spaceLg),
          FilledButton.icon(
            icon: const AppIcon(icon: AppIcons.export),
            label: Text(l10n.memExportAll),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          SizedBox(height: spacing.spaceSm),
          OutlinedButton.icon(
            icon: const AppIcon(icon: AppIcons.folder),
            label: Text(l10n.memExportCurrent),
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

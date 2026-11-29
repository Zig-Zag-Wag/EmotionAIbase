import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../services/seed_data.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_snack_bar.dart';
import '../../shared/widgets/app_state_view.dart';
import '../../widgets/app_icon.dart';
import 'memory_widgets.dart';

/// Memory space: five-category list, self-correction, space lock and export.
class MemoryPage extends ConsumerStatefulWidget {
  const MemoryPage({super.key});

  @override
  ConsumerState<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends ConsumerState<MemoryPage> {
  MemoryCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final spaces = ref.watch(demoMemorySpacesProvider);
    final spaceId = ref.watch(activeSpaceIdProvider);
    final activeSpace = spaces.firstWhere(
      (space) => space.id == spaceId,
      orElse: () => spaces.first,
    );
    final locked = activeSpace.unlockConditionRef != null;
    final memories = ref.watch(memoryProvider);

    return AppScaffold(
      title: l10n.pageMemory,
      actions: <Widget>[
        IconButton(
          icon: const AppIcon(icon: AppIcons.export),
          tooltip: l10n.memExport,
          onPressed: _export,
        ),
      ],
      body: Column(
        children: <Widget>[
          SpaceTabs(
            spaces: spaces,
            activeId: activeSpace.id,
            onSelect: (String id) =>
                ref.read(activeSpaceIdProvider.notifier).select(id),
          ),
          if (locked)
            AppBanner(
              message: l10n.memLocked,
              isWarning: true,
              // Explicit next-step action; not reusing onDismiss routing.
              onAction: () => context.push(AppRoutes.unlockManagement),
              actionLabel: l10n.pageUnlocks,
            ),
          MemoryFilterRow(
            selected: _category,
            onSelect: (MemoryCategory? value) =>
                setState(() => _category = value),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.spaceLg,
              vertical: spacing.spaceSm,
            ),
            child: Align(
              // Logical direction for RTL.
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                // Count only items in the current space (+ active category),
                // matching what the list actually shows.
                l10n.memSummary(
                  memories.value
                          ?.where(
                            (MemoryItem m) =>
                                m.spaceId == activeSpace.id &&
                                (_category == null || m.category == _category),
                          )
                          .length ??
                      0,
                ),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
          Expanded(
            child: locked
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.spaceLg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(l10n.fallbackUnlockLocked, textAlign: TextAlign.center),
                          SizedBox(height: spacing.spaceSm),
                          // Locked state gives a concrete path to unlock conditions.
                          FilledButton(
                            onPressed: () => context.push(AppRoutes.unlockManagement),
                            child: Text(l10n.pageUnlocks),
                          ),
                        ],
                      ),
                    ),
                  )
                : AppStateView<List<MemoryItem>>(
                    value: memories,
                    isEmpty: (List<MemoryItem> data) =>
                        data.where((item) => item.spaceId == activeSpace.id).isEmpty,
                    emptyMessage: l10n.fallbackEmptyMemories,
                    builder: (List<MemoryItem> data) {
                      final visible = data.where((item) {
                        if (item.spaceId != activeSpace.id) {
                          return false;
                        }
                        return _category == null || item.category == _category;
                      }).toList();
                      if (visible.isEmpty) {
                        return Center(child: Text(l10n.fallbackEmptyMemories));
                      }
                      return ListView.separated(
                        padding: EdgeInsets.all(spacing.spaceLg),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.spaceXs),
                        itemBuilder: (BuildContext context, int index) {
                          final item = visible[index];
                          return MemoryItemTile(
                            item: item,
                            onMarkOutdated: () =>
                                ref.read(memoryProvider.notifier).markOutdated(item.id),
                            onSelfCorrect: () => _selfCorrect(item),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _selfCorrect(MemoryItem item) async {
    final l10n = context.foundationL10n;
    final controller = TextEditingController(text: item.content);
    final corrected = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.memSelfCorrect),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l10n.memSelfCorrectHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (corrected != null && corrected.trim().isNotEmpty && mounted) {
      await ref
          .read(memoryProvider.notifier)
          .selfCorrect(item.id, corrected.trim());
    }
  }

  Future<void> _export() async {
    final l10n = context.foundationL10n;
    final allScopes = await showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext context) => const MemoryExportSheet(),
    );
    if (allScopes == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    try {
      final spaceId = allScopes ? null : ref.read(activeSpaceIdProvider);
      final json = await ref
          .read(memoryProvider.notifier)
          .exportSnapshot(spaceId: spaceId);
      final cards = await ref.read(characterListProvider.future);
      final combined =
          '$json\n${SeedData.buildCharacterJson(cards)}';
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(l10n.memGenerate),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(child: Text(combined)),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonClose),
            ),
            FilledButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: combined));
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: Text(l10n.memCopyJson),
            ),
          ],
        ),
      );
    } on Object {
      if (mounted) {
        showAppSnackBar(context, l10n.fallbackExportFailed);
      }
    }
  }
}


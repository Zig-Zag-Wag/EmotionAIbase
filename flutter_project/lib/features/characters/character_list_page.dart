import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_state_view.dart';
import '../../widgets/app_icon.dart';
import 'character_tile.dart';

/// Character list with persona filter, empty state and delete confirmation.
class CharacterListPage extends ConsumerStatefulWidget {
  const CharacterListPage({super.key});

  @override
  ConsumerState<CharacterListPage> createState() => _CharacterListPageState();
}

class _CharacterListPageState extends ConsumerState<CharacterListPage> {
  PersonaType? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final characters = ref.watch(characterListProvider);
    return AppScaffold(
      title: l10n.pageCharacters,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.characterEditorCreate),
        tooltip: l10n.commonCreate,
        child: const AppIcon(icon: AppIcons.add),
      ),
      body: Column(
        children: <Widget>[
          _PersonaFilter(
            selected: _filter,
            onSelect: (PersonaType? value) => setState(() => _filter = value),
          ),
          Expanded(
            child: AppStateView<List<CharacterCard>>(
              value: characters,
              isEmpty: (List<CharacterCard> data) => data.isEmpty,
              emptyMessage: l10n.fallbackEmptyCharacters,
              emptyActionLabel: l10n.commonCreate,
              // Error retry re-pulls data; empty action creates the first item.
              onRetry: () => ref.invalidate(characterListProvider),
              onEmptyAction: () => context.push(AppRoutes.characterEditorCreate),
              builder: (List<CharacterCard> data) {
                final filtered = _filter == null
                    ? data
                    : data
                          .where((card) => card.personaType == _filter)
                          .toList();
                if (filtered.isEmpty) {
                  // Filtered-empty is not "no characters": offer to clear the filter.
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(context.foundationSpacing.spaceLg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(l10n.charFilteredEmpty),
                          SizedBox(height: context.foundationSpacing.spaceSm),
                          TextButton(
                            onPressed: () => setState(() => _filter = null),
                            child: Text(l10n.commonAll),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.all(context.foundationSpacing.spaceLg),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      SizedBox(height: context.foundationSpacing.spaceSm),
                  itemBuilder: (BuildContext context, int index) {
                    final card = filtered[index];
                    return Dismissible(
                      key: ValueKey<String>(card.id),
                      confirmDismiss: (_) => _confirmDelete(card),
                      onDismissed: (_) => _removeWithUndo(card),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        color: Theme.of(context).colorScheme.errorContainer,
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: context.foundationSpacing.spaceLg,
                        ),
                        child: AppIcon(
                          icon: AppIcons.delete,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        // RTL-safe trailing alignment.
                      ),
                      child: CharacterTile(
                        card: card,
                        onDelete: () => _deleteCard(card),
                      ),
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

  /// Non-gesture delete path: confirm (danger-styled) then remove with Undo.
  Future<void> _deleteCard(CharacterCard card) async {
    final confirmed = await _confirmDelete(card);
    if (confirmed != true) {
      return;
    }
    await _removeWithUndo(card);
  }

  Future<void> _removeWithUndo(CharacterCard card) async {
    final l10n = context.foundationL10n;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(characterListProvider.notifier).remove(card.id);
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.charDeleted),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => ref.read(characterListProvider.notifier).add(card),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(CharacterCard card) async {
    final l10n = context.foundationL10n;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.charDeleteConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          // Danger-styled confirm; verb matches the action; commonConfirm not reused.
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
  }
}

class _PersonaFilter extends StatelessWidget {
  const _PersonaFilter({required this.selected, required this.onSelect});

  final PersonaType? selected;
  final void Function(PersonaType? value) onSelect;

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
              label: Text(l10n.charFilterAll),
              selected: selected == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          ...PersonaType.values.map(
            (type) => Padding(
              padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
              child: FilterChip(
                label: Text(l10n.personaName(type)),
                selected: selected == type,
                onSelected: (_) => onSelect(type),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

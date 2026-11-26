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
            onSelect: (PersonaType? value) =>
                setState(() => _filter = value),
          ),
          Expanded(
            child: AppStateView<List<CharacterCard>>(
              value: characters,
              isEmpty: (List<CharacterCard> data) => data.isEmpty,
              emptyMessage: l10n.fallbackEmptyCharacters,
              emptyActionLabel: l10n.commonCreate,
              onRetry: () => context.push(AppRoutes.characterEditorCreate),
              builder: (List<CharacterCard> data) {
                final filtered = _filter == null
                    ? data
                    : data.where((card) => card.personaType == _filter).toList();
                if (filtered.isEmpty) {
                  return Center(child: Text(l10n.fallbackEmptyCharacters));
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
                      onDismissed: (_) =>
                          ref.read(characterListProvider.notifier).remove(card.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        color: Theme.of(context).colorScheme.errorContainer,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.foundationSpacing.spaceLg,
                        ),
                        child: AppIcon(
                          icon: AppIcons.delete,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      child: CharacterTile(card: card),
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

  Future<bool?> _confirmDelete(CharacterCard card) async {
    final l10n = context.foundationL10n;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.charDeleteConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonConfirm),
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
            padding: EdgeInsets.only(right: spacing.spaceSm),
            child: FilterChip(
              label: Text(l10n.charFilterAll),
              selected: selected == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          ...PersonaType.values.map(
            (type) => Padding(
              padding: EdgeInsets.only(right: spacing.spaceSm),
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

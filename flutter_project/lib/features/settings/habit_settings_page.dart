import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_state_view.dart';
import '../../widgets/app_icon.dart';
/// Habit settings: character catchphrases and user preference habits (C6).
class HabitSettingsPage extends ConsumerStatefulWidget {
  const HabitSettingsPage({super.key});

  @override
  ConsumerState<HabitSettingsPage> createState() => _HabitSettingsPageState();
}

class _HabitSettingsPageState extends ConsumerState<HabitSettingsPage> {
  String? _characterId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final characters = ref.watch(availableCharactersProvider).value ?? const <CharacterCard>[];
    final profileAsync = ref.watch(habitProvider);
    final selectedId = _characterId ?? (characters.isEmpty ? null : characters.first.id);

    if (characters.isEmpty) {
      return AppScaffold(
        title: l10n.pageHabits,
        body: Center(child: Text(l10n.vtNoCharacter)),
      );
    }
    return AppScaffold(
      title: l10n.pageHabits,
      body: AppStateView<HabitProfile?>(
        value: profileAsync,
        builder: (HabitProfile? profile) {
          final current = profile ?? HabitProfile.empty(selectedId ?? '');
          final hasConflict = _hasDuplicate(current);
          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DropdownButton<String>(
                  isExpanded: true,
                  value: selectedId,
                  items: characters
                      .map((card) => DropdownMenuItem<String>(
                            value: card.id,
                            child: Text(card.name),
                          ))
                      .toList(),
                  onChanged: (String? value) {
                    setState(() => _characterId = value);
                    if (value != null) {
                      ref.read(activeCharacterIdProvider.notifier).select(value);
                    }
                  },
                ),
                if (hasConflict) AppBanner(message: l10n.hbConflict, isWarning: true),
                _HabitSection(
                  title: l10n.hbCharacterHabits,
                  entries: current.characterHabits,
                  onAdd: () => _add(current, HabitKind.characterHabit),
                  onRemove: (entry) => _remove(current, entry),
                ),
                _HabitSection(
                  title: l10n.hbUserPrefs,
                  entries: current.userPreferenceHabits,
                  onAdd: () => _add(current, HabitKind.userPreference),
                  onRemove: (entry) => _remove(current, entry),
                ),
                Text(l10n.hbSyncHint, style: Theme.of(context).textTheme.bodySmall),
                SizedBox(height: spacing.spaceLg),
                FilledButton(
                  onPressed: () => ref.read(habitProvider.notifier).save(current),
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _hasDuplicate(HabitProfile profile) {
    final character = profile.characterHabits.map((e) => e.content).toSet();
    return profile.userPreferenceHabits.any((e) => character.contains(e.content));
  }

  Future<void> _add(HabitProfile profile, HabitKind kind) async {
    final l10n = context.foundationL10n;
    final controller = TextEditingController();
    final content = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.hbAdd),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l10n.hbInputHint,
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
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || content.trim().isEmpty || !mounted) {
      return;
    }
    final entry = HabitEntry(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      kind: kind,
      content: content.trim(),
    );
    final next = kind == HabitKind.characterHabit
        ? HabitProfile(
            id: profile.id,
            characterId: profile.characterId,
            characterHabits: <HabitEntry>[...profile.characterHabits, entry],
            userPreferenceHabits: profile.userPreferenceHabits,
          )
        : HabitProfile(
            id: profile.id,
            characterId: profile.characterId,
            characterHabits: profile.characterHabits,
            userPreferenceHabits: <HabitEntry>[...profile.userPreferenceHabits, entry],
          );
    await ref.read(habitProvider.notifier).save(next);
  }

  Future<void> _remove(HabitProfile profile, HabitEntry entry) async {
    final l10n = context.foundationL10n;
    // Non-destructive guarantee: confirm + undo instead of one-tap permanent removal.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(entry.content),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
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
    if (confirmed != true || !mounted) {
      return;
    }
    final next = HabitProfile(
      id: profile.id,
      characterId: profile.characterId,
      characterHabits: profile.characterHabits
          .where((item) => item.id != entry.id)
          .toList(),
      userPreferenceHabits: profile.userPreferenceHabits
          .where((item) => item.id != entry.id)
          .toList(),
    );
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(habitProvider.notifier).save(next);
    if (!mounted) {
      return;
    }
    // ignore: use_build_context_synchronously, reason: messenger captured before await; mounted re-checked.
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.hbDeleted),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => ref.read(habitProvider.notifier).save(profile),
        ),
      ),
    );
  }
}

class _HabitSection extends StatelessWidget {
  const _HabitSection({
    required this.title,
    required this.entries,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final List<HabitEntry> entries;
  final VoidCallback onAdd;
  final void Function(HabitEntry entry) onRemove;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
            SizedBox(
              width: spacing.iconButtonSize,
              height: spacing.iconButtonSize,
              child: IconButton(
                icon: const AppIcon(icon: AppIcons.add),
                tooltip: l10n.hbAdd,
                onPressed: onAdd,
              ),
            ),
          ],
        ),
        if (entries.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.spaceMd),
            child: Text(l10n.hbEmpty, style: Theme.of(context).textTheme.bodySmall),
          ),
        ...entries.map(
          (entry) => ListTile(
            minTileHeight: spacing.listRowHeight,
            title: Text(entry.content),
            trailing: SizedBox(
              width: spacing.iconButtonSize,
              height: spacing.iconButtonSize,
              child: IconButton(
                icon: const AppIcon(icon: AppIcons.delete),
                tooltip: l10n.commonDelete,
                onPressed: () => onRemove(entry),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

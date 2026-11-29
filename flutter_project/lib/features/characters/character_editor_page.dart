import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_snack_bar.dart';
import '../../widgets/app_icon.dart';
import 'persona_preset_selector.dart';
import 'six_element_form.dart';

/// Create / edit a character card. Both routes share this widget.
class CharacterEditorPage extends ConsumerStatefulWidget {
  const CharacterEditorPage({this.characterId, super.key});

  final String? characterId;

  @override
  ConsumerState<CharacterEditorPage> createState() => _CharacterEditorPageState();
}

class _CharacterEditorPageState extends ConsumerState<CharacterEditorPage> {
  late final TextEditingController _name;
  late final TextEditingController _personality;
  late final TextEditingController _toneRef;
  late final TextEditingController _backstory;
  late final TextEditingController _relationship;
  late final TextEditingController _goals;
  late final TextEditingController _taboos;
  late PersonaType _personaType;
  Map<String, Object?>? _extendedFields;
  bool _dirty = false;
  bool _nameInvalid = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final defaults = PersonaDefaults.forType(PersonaType.custom, null);
    _name = TextEditingController(text: defaults.name);
    _personality = TextEditingController(text: defaults.personality);
    _toneRef = TextEditingController(text: defaults.toneRef);
    _backstory = TextEditingController(text: defaults.backstory);
    _relationship = TextEditingController(text: defaults.relationshipSetting);
    _goals = TextEditingController(text: defaults.goals);
    _taboos = TextEditingController(text: defaults.taboos);
    _personaType = PersonaType.custom;
    final id = widget.characterId;
    if (id != null) {
      ref.read(characterByIdProvider(id).future).then((card) {
        if (mounted && card != null && !_loaded) {
          _apply(card);
          _loaded = true;
        }
      });
    } else {
      _loaded = true;
    }
  }

  void _apply(CharacterCard card) {
    _name.text = card.name;
    _personality.text = card.personality;
    _toneRef.text = card.toneRef;
    _backstory.text = card.backstory;
    _relationship.text = card.relationshipSetting;
    _goals.text = card.goals;
    _taboos.text = card.taboos;
    _personaType = card.personaType;
    _extendedFields = card.extendedFields;
  }

  Future<void> _applyPreset(PersonaType type) async {
    // Don't silently overwrite edited fields.
    if (_dirty) {
      final discard = await _confirmDiscard(context);
      if (discard != true || !mounted) return;
    }
    final defaults = PersonaDefaults.forType(type, context.foundationL10n);
    setState(() {
      _personaType = type;
      _name.text = defaults.name;
      _personality.text = defaults.personality;
      _toneRef.text = defaults.toneRef;
      _backstory.text = defaults.backstory;
      _relationship.text = defaults.relationshipSetting;
      _goals.text = defaults.goals;
      _taboos.text = defaults.taboos;
      _dirty = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _personality.dispose();
    _toneRef.dispose();
    _backstory.dispose();
    _relationship.dispose();
    _goals.dispose();
    _taboos.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.foundationL10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _nameInvalid = true);
      return;
    }
    final now = DateTime.now();
    final card = CharacterCard(
      id: widget.characterId ?? 'custom-${now.microsecondsSinceEpoch}',
      name: _name.text.trim(),
      personality: _personality.text.trim(),
      toneRef: _toneRef.text.trim(),
      backstory: _backstory.text.trim(),
      relationshipSetting: _relationship.text.trim(),
      goals: _goals.text.trim(),
      taboos: _taboos.text.trim(),
      personaType: _personaType,
      type: widget.characterId == null ? CharacterType.custom : CharacterType.preset,
      extendedFields: _extendedFields,
      createdAt: now,
      updatedAt: now,
    );
    final error = await ref.read(characterListProvider.notifier).add(card);
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppSnackBar(context, l10n.editorSaveFailed);
      return;
    }
    setState(() => _dirty = false);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }
        final discard = await _confirmDiscard(context);
        if (discard == true && context.mounted) {
          setState(() => _dirty = false);
          context.pop();
        }
      },
      child: AppScaffold(
        title: widget.characterId == null ? l10n.editorNew : l10n.editorEdit,
        actions: <Widget>[
          IconButton(
            icon: const AppIcon(icon: AppIcons.save),
            tooltip: l10n.commonSave,
            onPressed: _save,
          ),
        ],
        body: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PersonaPresetSelector(
                selected: _personaType,
                onSelected: _applyPreset,
              ),
              SizedBox(height: spacing.spaceLg),
              SixElementForm(
                name: _name,
                personality: _personality,
                toneRef: _toneRef,
                backstory: _backstory,
                relationship: _relationship,
                goals: _goals,
                taboos: _taboos,
                nameError: _nameInvalid ? l10n.editorRequired : null,
                onChanged: () => setState(() { _dirty = true; _nameInvalid = false; }),
              ),
              _ExtendedFieldsPreview(fields: _extendedFields),
              _LinkedSettings(characterId: widget.characterId),
              SizedBox(height: spacing.spaceLg),
              FilledButton(
                onPressed: _save,
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDiscard(BuildContext dialogContext) {
    final l10n = dialogContext.foundationL10n;
    return showDialog<bool>(
      context: dialogContext,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.commonUnsavedChanges),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonKeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDiscard),
          ),
        ],
      ),
    );
  }
}

class _ExtendedFieldsPreview extends StatelessWidget {
  const _ExtendedFieldsPreview({required this.fields});

  final Map<String, Object?>? fields;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    final count = fields?.length ?? 0;
    return ExpansionTile(
      title: Text('${l10n.editorExtendedFields} ($count)'),
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.spaceLg),
          child: Text(
            count == 0 ? '{}' : jsonEncode(fields),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _LinkedSettings extends StatelessWidget {
  const _LinkedSettings({required this.characterId});

  final String? characterId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    return Column(
      children: <Widget>[
        ListTile(
          title: Text(l10n.setVoiceToneLink),
          trailing: const AppIcon(icon: AppIcons.settings),
          onTap: () => context.push(AppRoutes.voiceToneSettings),
        ),
        ListTile(
          title: Text(l10n.setHabitsLink),
          trailing: const AppIcon(icon: AppIcons.settings),
          onTap: () => context.push(AppRoutes.habitSettings),
        ),
        ListTile(
          title: Text(l10n.pageUnlocks),
          trailing: const AppIcon(icon: AppIcons.unlocks),
          onTap: () => context.push(AppRoutes.unlockManagement),
        ),
      ],
    );
  }
}




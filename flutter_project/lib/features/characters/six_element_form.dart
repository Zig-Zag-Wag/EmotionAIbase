import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/theme_extensions.dart';

/// Editable six-element form. Controllers are owned by the editor page.
class SixElementForm extends StatelessWidget {
  const SixElementForm({
    required this.name,
    required this.personality,
    required this.toneRef,
    required this.backstory,
    required this.relationship,
    required this.goals,
    required this.taboos,
    this.nameError,
    required this.onChanged,
    super.key,
  });

  final TextEditingController name;
  final TextEditingController personality;
  final TextEditingController toneRef;
  final TextEditingController backstory;
  final TextEditingController relationship;
  final TextEditingController goals;
  final TextEditingController taboos;
  final String? nameError;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return Column(
      children: <Widget>[
        _field(name, l10n.fieldName, spacing, maxLines: 1, error: nameError, hint: l10n.editorNameHint),
        _field(personality, l10n.fieldPersonality, spacing),
        _field(toneRef, l10n.fieldToneRef, spacing),
        _field(backstory, l10n.fieldBackstory, spacing, maxLines: 3),
        _field(relationship, l10n.fieldRelationship, spacing, maxLines: 3),
        _field(goals, l10n.fieldGoals, spacing),
        _field(taboos, l10n.fieldTaboos, spacing),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    FoundationSpacing spacing, {
    int maxLines = 2,
    String? error,
    String? hint,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.spaceMd),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}


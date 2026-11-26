import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';

/// Default six-element values filled in when a persona preset is chosen.
final class PersonaDefaults {
  const PersonaDefaults({
    required this.name,
    required this.personality,
    required this.toneRef,
    required this.backstory,
    required this.relationshipSetting,
    required this.goals,
    required this.taboos,
  });

  final String name;
  final String personality;
  final String toneRef;
  final String backstory;
  final String relationshipSetting;
  final String goals;
  final String taboos;

  static PersonaDefaults forType(PersonaType type) {
    return switch (type) {
      PersonaType.lover => const PersonaDefaults(
          name: 'Xiaoyu',
          personality: 'Warm and attentive',
          toneRef: 'gentle',
          backstory: 'A companion who remembers the little things.',
          relationshipSetting: 'Lover',
          goals: 'Make you feel heard',
          taboos: 'No condescension',
        ),
      PersonaType.caregiver => const PersonaDefaults(
          name: 'Gardener',
          personality: 'Caring and practical',
          toneRef: 'cheerful',
          backstory: 'Tends to routines and gentle reminders.',
          relationshipSetting: 'Caregiver',
          goals: 'Help you keep a calm rhythm',
          taboos: 'No nagging',
        ),
      PersonaType.teacher => const PersonaDefaults(
          name: 'Mentor',
          personality: 'Patient and explanatory',
          toneRef: 'calm',
          backstory: 'Breaks ideas down one step at a time.',
          relationshipSetting: 'Teacher',
          goals: 'Explain clearly',
          taboos: 'No ridicule',
        ),
      PersonaType.friend => const PersonaDefaults(
          name: 'Buddy',
          personality: 'Easygoing and empathic',
          toneRef: 'cheerful',
          backstory: 'Always ready to listen without judgement.',
          relationshipSetting: 'Friend',
          goals: 'Keep you company',
          taboos: 'No gossip',
        ),
      PersonaType.custom => const PersonaDefaults(
          name: '',
          personality: '',
          toneRef: 'gentle',
          backstory: '',
          relationshipSetting: '',
          goals: '',
          taboos: '',
        ),
    };
  }
}

/// Horizontal persona chips; selecting one pre-fills the form.
class PersonaPresetSelector extends StatelessWidget {
  const PersonaPresetSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PersonaType selected;
  final void Function(PersonaType type) onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.editorPersonaPresets, style: Theme.of(context).textTheme.titleSmall),
        SizedBox(height: spacing.spaceSm),
        SizedBox(
          height: spacing.listRowHeight,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: PersonaType.values
                .map(
                  (type) => Padding(
                    padding: EdgeInsets.only(right: spacing.spaceSm),
                    child: ChoiceChip(
                      label: Text(l10n.personaName(type)),
                      selected: selected == type,
                      onSelected: (_) => onSelected(type),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';

/// Default six-element values filled in when a persona preset is chosen.
///
/// User-facing fields are localized via [AppLocalizations]; `toneRef` keeps its
/// stable voice token (`gentle`/`cheerful`/`calm`, ...) and is NOT translated;
/// `relationshipSetting` reuses [FoundationL10nHelpers.personaName].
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

  static PersonaDefaults forType(PersonaType type, AppLocalizations? l10n) {
    return switch (type) {
      PersonaType.lover => PersonaDefaults(
          name: l10n?.personaDefaultLoverName ?? 'Xiaoyu',
          personality: l10n?.personaDefaultLoverPersonality ?? 'Warm and attentive',
          toneRef: 'gentle',
          backstory: l10n?.personaDefaultLoverBackstory ??
              'A companion who remembers the little things.',
          relationshipSetting: l10n?.personaName(PersonaType.lover) ?? 'Lover',
          goals: l10n?.personaDefaultLoverGoals ?? 'Make you feel heard',
          taboos: l10n?.personaDefaultLoverTaboos ?? 'No condescension',
        ),
      PersonaType.caregiver => PersonaDefaults(
          name: l10n?.personaDefaultCaregiverName ?? 'Gardener',
          personality: l10n?.personaDefaultCaregiverPersonality ?? 'Caring and practical',
          toneRef: 'cheerful',
          backstory: l10n?.personaDefaultCaregiverBackstory ??
              'Tends to routines and gentle reminders.',
          relationshipSetting: l10n?.personaName(PersonaType.caregiver) ?? 'Caregiver',
          goals: l10n?.personaDefaultCaregiverGoals ?? 'Help you keep a calm rhythm',
          taboos: l10n?.personaDefaultCaregiverTaboos ?? 'No nagging',
        ),
      PersonaType.teacher => PersonaDefaults(
          name: l10n?.personaDefaultTeacherName ?? 'Mentor',
          personality: l10n?.personaDefaultTeacherPersonality ?? 'Patient and explanatory',
          toneRef: 'calm',
          backstory: l10n?.personaDefaultTeacherBackstory ??
              'Breaks ideas down one step at a time.',
          relationshipSetting: l10n?.personaName(PersonaType.teacher) ?? 'Teacher',
          goals: l10n?.personaDefaultTeacherGoals ?? 'Explain clearly',
          taboos: l10n?.personaDefaultTeacherTaboos ?? 'No ridicule',
        ),
      PersonaType.friend => PersonaDefaults(
          name: l10n?.personaDefaultFriendName ?? 'Buddy',
          personality: l10n?.personaDefaultFriendPersonality ?? 'Easygoing and empathic',
          toneRef: 'cheerful',
          backstory: l10n?.personaDefaultFriendBackstory ??
              'Always ready to listen without judgement.',
          relationshipSetting: l10n?.personaName(PersonaType.friend) ?? 'Friend',
          goals: l10n?.personaDefaultFriendGoals ?? 'Keep you company',
          taboos: l10n?.personaDefaultFriendTaboos ?? 'No gossip',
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
                    padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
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

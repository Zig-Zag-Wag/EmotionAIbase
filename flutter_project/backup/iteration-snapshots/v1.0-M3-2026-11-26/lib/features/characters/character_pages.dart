import 'package:flutter/material.dart';

import '../../core/enums/app_icons.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_placeholder_page.dart';

/// Character list route (C4 / C7); real list arrives in M4.
class CharacterListPage extends StatelessWidget {
  const CharacterListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPlaceholderPage(
      title: context.foundationL10n.pageCharacters,
      icon: AppIcons.characters,
      description: context.foundationL10n.capabilityCharacter,
    );
  }
}

/// Character editor route; six elements and persona presets arrive in M4.
class CharacterEditorPage extends StatelessWidget {
  const CharacterEditorPage({this.characterId, super.key});

  final String? characterId;

  @override
  Widget build(BuildContext context) {
    final capability = context.foundationL10n.capabilityCharacter;
    return AppPlaceholderPage(
      title: context.foundationL10n.pageCharacterEditor,
      icon: AppIcons.edit,
      description: characterId == null ? capability : '$capability - $characterId',
    );
  }
}

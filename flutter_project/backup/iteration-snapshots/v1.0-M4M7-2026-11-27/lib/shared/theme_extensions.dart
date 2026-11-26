import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../l10n/generated/app_localizations.dart';

/// Semantic theme access so widgets never hardcode colors or dimensions.
extension FoundationThemeX on BuildContext {
  FoundationSpacing get foundationSpacing =>
      Theme.of(this).extension<FoundationSpacing>()!;

  FoundationSemanticColors get foundationColors =>
      Theme.of(this).extension<FoundationSemanticColors>()!;

  AppLocalizations get foundationL10n => AppLocalizations.of(this);
}

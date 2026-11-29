import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Frozen route paths (kebab-case) aligned with PRD §4.
abstract final class AppRoutes {
  static const String overview = '/';
  static const String voiceSession = '/session/:characterId';
  static const String characterList = '/characters';
  static const String characterEditorCreate = '/characters/create';
  static const String characterEditor = '/characters/:id/edit';
  static const String voiceToneSettings = '/settings/voice-tone';
  static const String habitSettings = '/settings/habits';
  static const String memorySpace = '/memory';
  static const String unlockManagement = '/unlocks';
  static const String settings = '/settings';
  static const String extensionGuide = '/extension-guide';
  static const String notFound = '/404';
}

/// Frozen route names aligned with PRD §4.
abstract final class AppRouteNames {
  static const String capabilityOverview = 'capabilityOverview';
  static const String voiceSession = 'voiceSession';
  static const String characterList = 'characterList';
  static const String characterEditor = 'characterEditor';
  static const String characterEditorCreate = 'characterEditorCreate';
  static const String voiceToneSettings = 'voiceToneSettings';
  static const String habitSettings = 'habitSettings';
  static const String memorySpace = 'memorySpace';
  static const String unlockManagement = 'unlockManagement';
  static const String settings = 'settings';
  static const String extensionGuide = 'extensionGuide';
  static const String notFound = 'notFound';
}

/// Pops through the router stack; deep links fall back to the overview.
///
/// Uses [Navigator.maybePop] (not [Navigator.pop]) so `PopScope.canPop == false`
/// (e.g. an unsaved-changes guard) is honored on AppBar-back and system-back,
/// preventing silent data loss. When there is nothing to pop we route to
/// overview without bypassing any `PopScope` on the current route.
Future<void> appBack(BuildContext context) async {
  if (context.canPop()) {
    await Navigator.of(context).maybePop();
  } else {
    context.go(AppRoutes.overview);
  }
}

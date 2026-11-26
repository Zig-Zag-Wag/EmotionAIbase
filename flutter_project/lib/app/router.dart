import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/characters/character_pages.dart';
import '../features/extension_guide/extension_guide_page.dart';
import '../features/memory/memory_page.dart';
import '../features/not_found/not_found_page.dart';
import '../features/overview/overview_page.dart';
import '../features/session/session_page.dart';
import '../features/settings/habit_settings_page.dart';
import '../features/settings/settings_pages.dart';
import '../features/settings/voice_tone_settings_page.dart';
import '../features/unlocks/unlock_management_page.dart';
import 'navigation.dart';

/// 11 PRD routes (character editor has two paths) plus the /404 fallback.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.overview,
  routes: <GoRoute>[
    GoRoute(
      path: AppRoutes.overview,
      name: AppRouteNames.capabilityOverview,
      builder: (BuildContext context, GoRouterState state) => const OverviewPage(),
    ),
    GoRoute(
      path: AppRoutes.voiceSession,
      name: AppRouteNames.voiceSession,
      builder: (BuildContext context, GoRouterState state) => SessionPage(
        characterId: state.pathParameters['characterId'] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.characterList,
      name: AppRouteNames.characterList,
      builder: (BuildContext context, GoRouterState state) => const CharacterListPage(),
    ),
    GoRoute(
      path: AppRoutes.characterEditorCreate,
      name: AppRouteNames.characterEditorCreate,
      builder: (BuildContext context, GoRouterState state) => const CharacterEditorPage(),
    ),
    GoRoute(
      path: AppRoutes.characterEditor,
      name: AppRouteNames.characterEditor,
      builder: (BuildContext context, GoRouterState state) => CharacterEditorPage(
        characterId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: AppRoutes.voiceToneSettings,
      name: AppRouteNames.voiceToneSettings,
      builder: (BuildContext context, GoRouterState state) => const VoiceToneSettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.habitSettings,
      name: AppRouteNames.habitSettings,
      builder: (BuildContext context, GoRouterState state) => const HabitSettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.memorySpace,
      name: AppRouteNames.memorySpace,
      builder: (BuildContext context, GoRouterState state) => const MemoryPage(),
    ),
    GoRoute(
      path: AppRoutes.unlockManagement,
      name: AppRouteNames.unlockManagement,
      builder: (BuildContext context, GoRouterState state) => const UnlockManagementPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      name: AppRouteNames.settings,
      builder: (BuildContext context, GoRouterState state) => const SettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.extensionGuide,
      name: AppRouteNames.extensionGuide,
      builder: (BuildContext context, GoRouterState state) => const ExtensionGuidePage(),
    ),
    GoRoute(
      path: AppRoutes.notFound,
      name: AppRouteNames.notFound,
      builder: (BuildContext context, GoRouterState state) => const NotFoundPage(),
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) => const NotFoundPage(),
);

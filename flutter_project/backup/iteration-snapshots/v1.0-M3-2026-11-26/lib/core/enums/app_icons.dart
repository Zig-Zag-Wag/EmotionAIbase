import 'package:flutter/material.dart';

/// Centralized icon identifiers for the reference app.
/// No SVG source exists in the baseline, so Material icons back the wrapper
/// until derived apps supply branded assets.
enum AppIcons {
  overview(Icons.dashboard_outlined),
  session(Icons.mic_none),
  characters(Icons.people_outline),
  memory(Icons.psychology_outlined),
  unlocks(Icons.lock_outline),
  settings(Icons.settings_outlined),
  guide(Icons.menu_book_outlined),
  notFound(Icons.explore_off_outlined),
  add(Icons.add),
  edit(Icons.edit_outlined),
  delete(Icons.delete_outline),
  back(Icons.arrow_back),
  close(Icons.close);

  const AppIcons(this.iconData);

  final IconData iconData;
}

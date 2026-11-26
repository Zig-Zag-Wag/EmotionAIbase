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
  save(Icons.save_outlined),
  delete(Icons.delete_outline),
  back(Icons.arrow_back),
  close(Icons.close),
  chevronRight(Icons.chevron_right),
  forwardArrow(Icons.arrow_forward_ios),
  lock(Icons.lock_outline),
  export(Icons.file_download_outlined),
  folder(Icons.folder_outlined),
  tune(Icons.tune),
  info(Icons.info_outline),
  inbox(Icons.inbox_outlined),
  error(Icons.error_outline);

  const AppIcons(this.iconData);

  final IconData iconData;
}

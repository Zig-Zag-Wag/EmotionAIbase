import 'package:flutter/material.dart';

import '../core/enums/app_icons.dart';

/// Single icon API for pages: enum-based, theme-aware and size-configurable.
class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.icon,
    this.size = 24.0,
    this.color,
    this.semanticsLabel,
  });

  final AppIcons icon;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon.iconData,
      size: size,
      color: color ?? Theme.of(context).iconTheme.color,
      semanticLabel: semanticsLabel,
    );
  }
}

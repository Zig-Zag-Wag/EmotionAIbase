import 'package:flutter/material.dart';

/// Lightweight transient feedback using the theme's inverse surface.
void showAppSnackBar(BuildContext context, String message) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: scheme.inverseSurface,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

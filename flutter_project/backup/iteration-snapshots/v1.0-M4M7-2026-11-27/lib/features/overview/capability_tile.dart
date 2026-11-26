import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/enums/app_icons.dart';
import '../../../shared/theme_extensions.dart';
import '../../../widgets/app_icon.dart';

/// One capability entry in the overview grid.
final class CapabilityEntry {
  const CapabilityEntry({
    required this.icon,
    required this.title,
    required this.description,
    required this.route,
  });

  final AppIcons icon;
  final String title;
  final String description;
  final String route;
}

class CapabilityTile extends StatelessWidget {
  const CapabilityTile({required this.entry, super.key});

  final CapabilityEntry entry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: spacing.listRowHeight * 1.6,
      child: Card(
        color: scheme.surfaceContainerLow,
        child: InkWell(
          onTap: () => context.push(entry.route),
          borderRadius: BorderRadius.circular(spacing.radiusLg),
          child: Padding(
            padding: EdgeInsets.all(spacing.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppIcon(icon: entry.icon, size: spacing.spaceXl, color: scheme.primary),
                SizedBox(height: spacing.spaceSm),
                Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: spacing.spaceXs),
                Expanded(
                  child: Text(
                    entry.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

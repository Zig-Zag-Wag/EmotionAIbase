import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:foundation/foundation.dart';

import '../../app/navigation.dart';
import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../services/gateway_config.dart';
import '../../services/seed_data.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/adapter_status_chip.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_snack_bar.dart';
import '../../widgets/app_icon.dart';

/// Settings: language, adapter mode, persona preset, entries and total delete.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final locale = ref.watch(localeProvider);
    final mode = ref.watch(adapterModeProvider).value ?? AdapterMode.local;
    final status = ref.watch(adapterStatusProvider);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return AppScaffold(
      title: l10n.pageSettings,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.setLanguage,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: spacing.spaceSm),
            RadioGroup<String>(
              groupValue: locale.languageCode,
              onChanged: (String? value) {
                if (value == 'zh') {
                  ref.read(localeProvider.notifier).useChinese();
                } else {
                  ref.read(localeProvider.notifier).useEnglish();
                }
                ref.read(settingsProvider.notifier).setLocale(value ?? 'en');
              },
              child: Column(
                children: <Widget>[
                  RadioListTile<String>(
                    title: Text(l10n.commonEnglish),
                    value: 'en',
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.commonChinese),
                    value: 'zh',
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.setAdapter),
              subtitle: Text(l10n.setAdapterHint),
              trailing: AdapterStatusChip(status: status),
            ),
            RadioGroup<AdapterMode>(
              groupValue: mode,
              onChanged: (AdapterMode? value) {
                if (value != null) {
                  ref.read(adapterModeProvider.notifier).setMode(value);
                }
              },
              child: Column(
                children: <Widget>[
                  RadioListTile<AdapterMode>(
                    title: Text(l10n.adapterLocal),
                    value: AdapterMode.local,
                  ),
                  RadioListTile<AdapterMode>(
                    title: Text(l10n.adapterRemote),
                    value: AdapterMode.remote,
                  ),
                ],
              ),
            ),
            if (status == AdapterStatus.degraded)
              AppBanner(message: l10n.setRemoteFallbackHint, isWarning: true),
            const Divider(),
            const _GatewayConfigSection(),
            const Divider(),
            ListTile(
              title: Text(l10n.setPersonaPreset),
              trailing: DropdownButton<String>(
                value: settings.activePersonaPreset ?? 'lover',
                // `value` keeps the stable wire token; the visible label is localized.
                items:
                    <String>[
                          'lover',
                          'caregiver',
                          'teacher',
                          'friend',
                          'custom',
                        ]
                        .map(
                          (value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              l10n.personaName(PersonaType.fromWire(value)),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (String? value) =>
                    ref.read(settingsProvider.notifier).setPersonaPreset(value),
              ),
            ),
            const Divider(),
            SettingLink(
              icon: AppIcons.settings,
              label: l10n.setVoiceToneLink,
              route: AppRoutes.voiceToneSettings,
            ),
            SettingLink(
              icon: AppIcons.settings,
              label: l10n.setHabitsLink,
              route: AppRoutes.habitSettings,
            ),
            SettingLink(
              icon: AppIcons.guide,
              label: l10n.setGuideLink,
              route: AppRoutes.extensionGuide,
            ),
            const Divider(),
            SizedBox(
              height: spacing.buttonHeight,
              child: OutlinedButton.icon(
                icon: const AppIcon(icon: AppIcons.delete),
                label: Text(l10n.setDeleteData),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ),
            SizedBox(height: spacing.spaceLg),
            Text(l10n.setAbout, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.foundationL10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.setDeleteData),
        content: Text(l10n.setDeleteConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          // Danger-styled confirm; verb matches the destructive action.
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.setDeleteData),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final storage = await ref.read(storageServiceProvider.future);
    await SeedData.clearAll(storage);
    await SeedData.seedIfEmpty(storage);
    ref.invalidate(characterListProvider);
    ref.invalidate(memoryProvider);
    if (context.mounted) {
      showAppSnackBar(context, l10n.setDeleteDone);
    }
  }
}

class SettingLink extends StatelessWidget {
  const SettingLink({
    required this.icon,
    required this.label,
    required this.route,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: context.foundationSpacing.listRowHeight,
      leading: AppIcon(icon: icon),
      title: Text(label),
      trailing: const AppIcon(icon: AppIcons.chevronRight),
      onTap: () => context.push(route),
    );
  }
}

/// Gateway connection settings. Local fallback stays active when left blank.
class _GatewayConfigSection extends ConsumerStatefulWidget {
  const _GatewayConfigSection();

  @override
  ConsumerState<_GatewayConfigSection> createState() =>
      _GatewayConfigSectionState();
}

class _GatewayConfigSectionState extends ConsumerState<_GatewayConfigSection> {
  late final TextEditingController _baseUrlController;
  late final TextEditingController _tokenController;

  @override
  void initState() {
    super.initState();
    final config = ref.read(gatewayConfigProvider).value ?? GatewayConfig.empty;
    _baseUrlController = TextEditingController(text: config.baseUrl);
    _tokenController = TextEditingController(text: config.token);
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(gatewayConfigControllerProvider.notifier).save(
          baseUrl: _baseUrlController.text,
          token: _tokenController.text,
        );
    if (mounted) {
      showAppSnackBar(context, context.foundationL10n.gatewaySaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.gatewayTitle, style: Theme.of(context).textTheme.titleSmall),
        SizedBox(height: spacing.spaceSm),
        TextField(
          controller: _baseUrlController,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: l10n.gatewayBaseUrl,
            border: const OutlineInputBorder(),
          ),
        ),
        SizedBox(height: spacing.spaceSm),
        TextField(
          controller: _tokenController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: l10n.gatewayToken,
            border: const OutlineInputBorder(),
          ),
        ),
        SizedBox(height: spacing.spaceSm),
        SizedBox(
          height: spacing.buttonHeight,
          child: FilledButton.icon(
            icon: const AppIcon(icon: AppIcons.settings),
            label: Text(l10n.commonSave),
            onPressed: _save,
          ),
        ),
      ],
    );
  }
}

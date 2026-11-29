import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reference/l10n/generated/app_localizations.dart';

import '../../app/navigation.dart';
import 'package:foundation/foundation.dart';

import '../../providers/providers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/app_scaffold.dart';
/// Timbre (C2) + tone (C5) settings, stored separately per character.
class VoiceToneSettingsPage extends ConsumerStatefulWidget {
  const VoiceToneSettingsPage({super.key});

  @override
  ConsumerState<VoiceToneSettingsPage> createState() => _VoiceToneSettingsPageState();
}

class _VoiceToneSettingsPageState extends ConsumerState<VoiceToneSettingsPage> {
  String? _characterId;
  String _voiceId = DEFAULT_TIMBRE_ID;
  String _toneId = DEFAULT_TONE_ID;
  double _rate = 1.0;
  double _pitch = 1.0;

  Future<void> _loadProfile(String characterId) async {
    final profile = await ref.read(voiceToneProvider.future);
    if (!mounted) {
      return;
    }
    setState(() {
      _voiceId = profile?.voiceId ?? DEFAULT_TIMBRE_ID;
      _toneId = profile?.toneId ?? DEFAULT_TONE_ID;
      _rate = (profile?.voiceParams?['rate'] as num?)?.toDouble() ?? 1.0;
      _pitch = (profile?.voiceParams?['pitch'] as num?)?.toDouble() ?? 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final characters = ref.watch(availableCharactersProvider).value ?? const <CharacterCard>[];
    final timbres = ref.watch(availableTimbresProvider).value ?? const <TimbreProfile>[];
    final tones = ref.watch(availableTonesProvider).value ?? const <ToneProfile>[];
    final selectedId = _characterId ?? (characters.isEmpty ? null : characters.first.id);

    if (characters.isEmpty) {
      return AppScaffold(
        title: l10n.pageVoiceTone,
        body: Center(child: _NoCharacterPrompt(l10n)),
      );
    }
    return AppScaffold(
      title: l10n.pageVoiceTone,
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.all(spacing.spaceLg),
              child: DropdownButton<String>(
                isExpanded: true,
                value: selectedId,
                items: characters
                    .map((card) => DropdownMenuItem<String>(
                          value: card.id,
                          child: Text(card.name),
                        ))
                    .toList(),
                onChanged: (String? value) {
                  setState(() => _characterId = value);
                  if (value != null) {
                    ref.read(activeCharacterIdProvider.notifier).select(value);
                    unawaited(_loadProfile(value));
                  }
                },
              ),
            ),
            TabBar(
              tabs: <Widget>[
                Tab(text: l10n.vtTimbre),
                Tab(text: l10n.vtTone),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  _TimbreTab(
                    timbres: timbres,
                    voiceId: _voiceId,
                    rate: _rate,
                    pitch: _pitch,
                    onVoice: (String value) => setState(() => _voiceId = value),
                    onRate: (double value) => setState(() => _rate = value),
                    onPitch: (double value) => setState(() => _pitch = value),
                  ),
                  _ToneTab(
                    tones: tones,
                    toneId: _toneId,
                    onTone: (String value) => setState(() => _toneId = value),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(spacing.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l10n.vtSeparationHint, style: Theme.of(context).textTheme.bodySmall),
                  SizedBox(height: spacing.spaceSm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _preview(selectedId),
                          child: Text(l10n.commonPreview),
                        ),
                      ),
                      SizedBox(width: spacing.spaceSm),
                      Expanded(
                        child: FilledButton(
                          onPressed: selectedId == null ? null : () => _save(selectedId),
                          child: Text(l10n.commonSave),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(String characterId) async {
    final profile = VoiceProfile(
      id: 'voice-$characterId',
      characterId: characterId,
      voiceId: _voiceId,
      voiceParams: <String, Object?>{'rate': _rate, 'pitch': _pitch},
      toneId: _toneId,
    );
    await ref.read(voiceToneProvider.notifier).save(profile);
  }

  Future<void> _preview(String? characterId) async {
    if (characterId == null) {
      return;
    }
    final previewText = context.foundationL10n.commonPreview;
    final localeCode = ref.read(localeProvider).languageCode;
    final bundle = await ref.read(adapterBundleProvider.future);
    final timbre = TimbreProfile(
      id: _voiceId,
      label: _voiceId,
      params: <String, Object?>{'rate': _rate, 'pitch': _pitch},
    );
    final tone = ToneProfile(id: _toneId, label: _toneId);
    await bundle.audioOutput.speak(
      VoiceUtterance(
        text: previewText,
        timbre: timbre,
        tone: tone,
        locale: localeCode,
      ),
    );
  }
}

class _TimbreTab extends StatelessWidget {
  const _TimbreTab({
    required this.timbres,
    required this.voiceId,
    required this.rate,
    required this.pitch,
    required this.onVoice,
    required this.onRate,
    required this.onPitch,
  });

  final List<TimbreProfile> timbres;
  final String voiceId;
  final double rate;
  final double pitch;
  final void Function(String value) onVoice;
  final void Function(double value) onRate;
  final void Function(double value) onPitch;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return ListView(
      padding: EdgeInsets.all(spacing.spaceLg),
      children: <Widget>[
        Text(l10n.vtVoice, style: Theme.of(context).textTheme.titleSmall),
        RadioGroup<String>(
          groupValue: voiceId,
          onChanged: (String? value) => onVoice(value ?? voiceId),
          child: Column(
            children: timbres
                .map((timbre) => RadioListTile<String>(
                      title: Text(timbre.label),
                      value: timbre.id,
                    ))
                .toList(),
          ),
        ),
        // Visible name + current value; `label` here is only the drag bubble,
        // so wrap in Semantics and add `semanticFormatterCallback`.
        _LabeledSlider(
          label: l10n.vtRate,
          value: rate,
          min: 0.5,
          max: 2.0,
          unit: 'x',
          onChanged: onRate,
        ),
        _LabeledSlider(
          label: l10n.vtPitch,
          value: pitch,
          min: 0.5,
          max: 2.0,
          onChanged: onPitch,
        ),
      ],
    );
  }
}

class _ToneTab extends StatelessWidget {
  const _ToneTab({
    required this.tones,
    required this.toneId,
    required this.onTone,
  });

  final List<ToneProfile> tones;
  final String toneId;
  final void Function(String value) onTone;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(context.foundationSpacing.spaceLg),
      children: <Widget>[
        RadioGroup<String>(
          groupValue: toneId,
          onChanged: (String? value) => onTone(value ?? toneId),
          child: Column(
            children: tones
                .map((tone) => RadioListTile<String>(
                      title: Text(tone.label),
                      value: tone.id,
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}


/// Slider with a visible accessible name + current value and proper semantics.
class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final textTheme = Theme.of(context).textTheme;
    final valueText = '${value.toStringAsFixed(2)}$unit';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.spaceSm),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(label, style: textTheme.labelLarge)),
              Text(
                valueText,
                style: textTheme.labelLarge?.copyWith(
                  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        Semantics(
          label: label,
          value: valueText,
          slider: true,
          child: Slider(
            // NOTE: Slider.label is the drag bubble value, not an accessible name.
            label: valueText,
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            semanticFormatterCallback: (double v) => '${v.toStringAsFixed(2)}$unit',
          ),
        ),
      ],
    );
  }
}



class _NoCharacterPrompt extends StatelessWidget {
  const _NoCharacterPrompt(this.l10n);

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    return Padding(
      padding: EdgeInsets.all(spacing.spaceLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.vtNoCharacter, textAlign: TextAlign.center),
          SizedBox(height: spacing.spaceSm),
          // Empty/unavailable state gives a concrete next step.
          FilledButton(
            onPressed: () => context.push(AppRoutes.characterEditorCreate),
            child: Text(l10n.commonCreate),
          ),
        ],
      ),
    );
  }
}


import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums/app_icons.dart';
import '../../providers/providers.dart';
import '../../shared/theme_extensions.dart';
import '../../shared/widgets/adapter_status_chip.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../widgets/app_icon.dart';
import 'session_widgets.dart';

/// Voice session: mic toggle + permanent text fallback + interruptible replies.
class SessionPage extends ConsumerStatefulWidget {
  const SessionPage({required this.characterId, super.key});

  final String characterId;

  @override
  ConsumerState<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends ConsumerState<SessionPage> {
  final TextEditingController _input = TextEditingController();
  StreamSubscription<RecognitionEvent>? _asr;
  bool _listening = false;
  bool _micDenied = false;
  String _recognized = '';
  String _partial = '';

  @override
  void dispose() {
    unawaited(_asr?.cancel());
    _input.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _asr?.cancel();
      _asr = null;
      final port = await ref.read(audioInputPortProvider.future);
      await port.stopListening();
      setState(() => _listening = false);
      final text = _recognized.trim();
      if (text.isNotEmpty) {
        _send(text);
      }
      _recognized = '';
      _partial = '';
      return;
    }
    final port = await ref.read(audioInputPortProvider.future);
    final granted = await port.requestPermission();
    if (!granted) {
      setState(() => _micDenied = true);
      return;
    }
    final locale = ref.read(localeProvider).languageCode == 'zh'
        ? 'zh_CN'
        : 'en_US';
    final stream = port.startListening(locale: locale);
    _asr = stream.listen(_onAsr, onError: (_) => _asrFailure());
    setState(() {
      _listening = true;
      _micDenied = false;
      _recognized = '';
      _partial = '';
    });
  }

  void _onAsr(RecognitionEvent event) {
    switch (event) {
      case RecognitionPartial(:final text):
        setState(() => _partial = text);
      case RecognitionFinal(:final text):
        setState(() {
          _recognized = text;
          _partial = '';
        });
      case RecognitionFailure():
        _asrFailure();
    }
  }

  void _asrFailure() {
    if (!mounted) {
      return;
    }
    setState(() {
      _micDenied = true;
      _listening = false;
    });
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _input.clear();
    ref
        .read(activeSessionProvider.notifier)
        .start(characterId: widget.characterId, userText: trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.foundationL10n;
    final spacing = context.foundationSpacing;
    final session =
        ref.watch(activeSessionProvider).value ?? const SessionViewState();
    final character = ref
        .watch(characterByIdProvider(widget.characterId))
        .value;
    final profile = ref.watch(voiceToneProvider).value;
    final status = ref.watch(adapterStatusProvider);
    final busy =
        session.phase == SessionPhase.loading ||
        session.phase == SessionPhase.listening ||
        session.phase == SessionPhase.processing ||
        session.phase == SessionPhase.speaking;
    final transcript = List<TranscriptEntry>.from(session.transcript);
    return AppScaffold(
      title: l10n.pageSession,
      actions: <Widget>[
        Flexible(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.spaceSm),
            child: AdapterStatusChip(status: status),
          ),
        ),
        SizedBox(
          width: spacing.iconButtonSize,
          height: spacing.iconButtonSize,
          child: IconButton(
            icon: const AppIcon(icon: AppIcons.settings),
            tooltip: l10n.sessionTimbreTone,
            onPressed: () => _openVoiceToneSheet(profile),
          ),
        ),
      ],
      body: Column(
        children: <Widget>[
          if (_micDenied)
            AppBanner(
              message: l10n.sessionAsrDegraded,
              isWarning: true,
              onDismiss: () => setState(() => _micDenied = false),
            ),
          CharacterContextStrip(
            character: character,
            timbreId: profile?.voiceId ?? DEFAULT_TIMBRE_ID,
            toneId: profile?.toneId ?? DEFAULT_TONE_ID,
            onSettings: () => _openVoiceToneSheet(profile),
          ),
          Expanded(
            child: TranscriptList(entries: transcript, partial: _partial),
          ),
          SessionStateIndicator(
            phase: session.phase,
            ttsOn: status != AdapterStatus.degraded,
            asrOn: !_micDenied,
            failureCode: session.failureCode,
            onRetry: () => ref.read(activeSessionProvider.notifier).retry(),
          ),
          ControlDock(
            listening: _listening,
            busy: busy,
            controller: _input,
            onMic: _toggleMic,
            onSend: () => _send(_input.text),
            onInterrupt: () =>
                ref.read(activeSessionProvider.notifier).cancel(),
          ),
        ],
      ),
    );
  }

  Future<void> _openVoiceToneSheet(VoiceProfile? profile) async {
    final timbres = await ref.read(availableTimbresProvider.future);
    final tones = await ref.read(availableTonesProvider.future);
    if (!mounted) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      // Allow the sheet to grow + scroll at large text scales / short heights.
      isScrollControlled: true,
      builder: (BuildContext context) => _VoiceToneSheet(
        characterId: widget.characterId,
        timbres: timbres,
        tones: tones,
        profile: profile,
        onSave: (VoiceProfile next) =>
            ref.read(voiceToneProvider.notifier).save(next),
      ),
    );
  }
}

/// Bottom sheet for switching timbre (C2) and tone (C5) of the active character.
class _VoiceToneSheet extends StatefulWidget {
  const _VoiceToneSheet({
    required this.characterId,
    required this.timbres,
    required this.tones,
    required this.profile,
    required this.onSave,
  });

  final String characterId;
  final List<TimbreProfile> timbres;
  final List<ToneProfile> tones;
  final VoiceProfile? profile;
  final Future<void> Function(VoiceProfile profile) onSave;

  @override
  State<_VoiceToneSheet> createState() => _VoiceToneSheetState();
}

class _VoiceToneSheetState extends State<_VoiceToneSheet> {
  late String _voiceId;
  late String _toneId;

  @override
  void initState() {
    super.initState();
    _voiceId = widget.profile?.voiceId ?? DEFAULT_TIMBRE_ID;
    _toneId = widget.profile?.toneId ?? DEFAULT_TONE_ID;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    return Padding(
      padding: EdgeInsets.all(spacing.spaceLg),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.sessionTimbreTone,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: spacing.spaceMd),
              RadioGroup<String>(
                groupValue: _voiceId,
                onChanged: (String? value) =>
                    setState(() => _voiceId = value ?? _voiceId),
                child: Column(
                  children: widget.timbres
                      .map(
                        (timbre) => RadioListTile<String>(
                          title: Text(timbre.label),
                          value: timbre.id,
                        ),
                      )
                      .toList(),
                ),
              ),
              const Divider(),
              RadioGroup<String>(
                groupValue: _toneId,
                onChanged: (String? value) =>
                    setState(() => _toneId = value ?? _toneId),
                child: Column(
                  children: widget.tones
                      .map(
                        (tone) => RadioListTile<String>(
                          title: Text(tone.label),
                          value: tone.id,
                        ),
                      )
                      .toList(),
                ),
              ),
              SizedBox(height: spacing.spaceMd),
              FilledButton(
                onPressed: () async {
                  await widget.onSave(
                    VoiceProfile(
                      id: 'voice-${widget.characterId}',
                      characterId: widget.characterId,
                      voiceId: _voiceId,
                      toneId: _toneId,
                    ),
                  );
                  if (context.mounted) {
                    context.pop();
                  }
                },
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


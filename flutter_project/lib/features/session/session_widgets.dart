import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

import '../../core/enums/app_icons.dart';
import '../../providers/session_notifier.dart';
import '../../shared/l10n_helpers.dart';
import '../../shared/theme_extensions.dart';
import '../../widgets/app_icon.dart';

/// Character context strip above the transcript.
class CharacterContextStrip extends StatelessWidget {
  const CharacterContextStrip({
    required this.character,
    required this.timbreId,
    required this.toneId,
    required this.onSettings,
    super.key,
  });

  final CharacterCard? character;
  final String timbreId;
  final String toneId;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.foundationL10n;
    return ListTile(
      minTileHeight: spacing.listRowHeight,
      leading: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        child: Text(
          character == null ? '?' : character!.name.characters.first.toUpperCase(),
          style: TextStyle(color: scheme.onPrimaryContainer),
        ),
      ),
      title: Text(character?.name ?? l10n.sessionNoCharacter),
      subtitle: Text(
        character == null
            ? l10n.sessionTimbreTone
            : '${l10n.personaName(character!.personaType)} · $timbreId / $toneId',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: SizedBox(
        width: spacing.iconButtonSize,
        height: spacing.iconButtonSize,
        child: IconButton(
          icon: const AppIcon(icon: AppIcons.tune),
          tooltip: l10n.sessionTimbreTone,
          onPressed: onSettings,
        ),
      ),
    );
  }
}

/// Transcript bubbles. Even indexes are the user, odd indexes the character.
class TranscriptList extends StatelessWidget {
  const TranscriptList({required this.lines, super.key});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    if (lines.isEmpty) {
      return Center(
        child: Text(
          context.foundationL10n.sessionIdle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.all(spacing.spaceLg),
      itemCount: lines.length,
      itemBuilder: (BuildContext context, int index) {
        final fromUser = index.isEven;
        final scheme = Theme.of(context).colorScheme;
        return Align(
          alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.only(bottom: spacing.spaceSm),
            padding: EdgeInsets.symmetric(
              horizontal: spacing.spaceMd,
              vertical: spacing.spaceSm,
            ),
            constraints: BoxConstraints(maxWidth: spacing.spaceHuge * 6),
            decoration: BoxDecoration(
              color: fromUser ? scheme.primaryContainer : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(spacing.radiusLg),
            ),
            child: Text(
              lines[index],
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        );
      },
    );
  }
}

/// Phase indicator with the audio-path badges.
class SessionStateIndicator extends StatelessWidget {
  const SessionStateIndicator({
    required this.phase,
    required this.ttsOn,
    required this.asrOn,
    super.key,
  });

  final SessionPhase phase;
  final bool ttsOn;
  final bool asrOn;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    final label = switch (phase) {
      SessionPhase.loading => l10n.fallbackLoading,
      SessionPhase.listening => l10n.sessionListening,
      SessionPhase.processing => l10n.sessionProcessing,
      SessionPhase.speaking => l10n.sessionSpeaking,
      SessionPhase.done => l10n.sessionDone,
      SessionPhase.error => l10n.fallbackErrorGeneric,
      SessionPhase.idle => l10n.sessionIdle,
    };
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.spaceLg,
        vertical: spacing.spaceSm,
      ),
      child: Row(
        children: <Widget>[
          if (phase == SessionPhase.loading ||
              phase == SessionPhase.listening ||
              phase == SessionPhase.processing ||
              phase == SessionPhase.speaking)
            Padding(
              padding: EdgeInsets.only(right: spacing.spaceSm),
              child: SizedBox(
                width: spacing.spaceLg,
                height: spacing.spaceLg,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            l10n.sessionAudioPaths(
              asrOn ? l10n.sessionOn : l10n.sessionOff,
              ttsOn ? l10n.sessionOn : l10n.sessionOff,
            ),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Mic toggle, permanent text fallback and interrupt action.
class ControlDock extends StatelessWidget {
  const ControlDock({
    required this.listening,
    required this.busy,
    required this.controller,
    required this.onMic,
    required this.onSend,
    required this.onInterrupt,
    super.key,
  });

  final bool listening;
  final bool busy;
  final TextEditingController controller;
  final VoidCallback onMic;
  final VoidCallback onSend;
  final VoidCallback onInterrupt;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.foundationL10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(spacing.spaceLg),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: spacing.micButtonSize,
              height: spacing.micButtonSize,
              child: FilledButton(
                style: FilledButton.styleFrom(shape: const CircleBorder()),
                onPressed: onMic,
                child: AppIcon(
                  icon: listening ? AppIcons.close : AppIcons.session,
                  size: spacing.spaceXl,
                  color: scheme.onPrimary,
                ),
              ),
            ),
            SizedBox(width: spacing.spaceSm),
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: l10n.sessionTypeHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            SizedBox(width: spacing.spaceSm),
            if (busy)
              SizedBox(
                height: spacing.buttonHeight,
                child: OutlinedButton(
                  onPressed: onInterrupt,
                  child: Text(l10n.sessionInterrupt),
                ),
              )
            else
              SizedBox(
                height: spacing.buttonHeight,
                child: FilledButton(
                  onPressed: onSend,
                  child: Text(l10n.sessionSend),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

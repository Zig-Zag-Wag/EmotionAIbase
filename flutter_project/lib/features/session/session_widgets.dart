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
          character == null
              ? '?'
              : character!.name.characters.first.toUpperCase(),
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

/// Transcript bubbles. Sender comes from [TranscriptEntry.role], not index parity.
class TranscriptList extends StatelessWidget {
  const TranscriptList({required this.entries, this.partial = '', super.key});

  final List<TranscriptEntry> entries;

  /// In-progress user speech; rendered transiently, replaced not appended.
  final String partial;

  @override
  Widget build(BuildContext context) {
    final spacing = context.foundationSpacing;
    final l10n = context.foundationL10n;
    final scheme = Theme.of(context).colorScheme;
    final hasPartial = partial.trim().isNotEmpty;
    if (entries.isEmpty && !hasPartial) {
      return Center(
        child: Text(
          l10n.sessionIdle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    final itemCount = entries.length + (hasPartial ? 1 : 0);
    return ListView.builder(
      padding: EdgeInsets.all(spacing.spaceLg),
      itemCount: itemCount,
      itemBuilder: (BuildContext context, int index) {
        final isPartial = hasPartial && index == entries.length;
        final fromUser = isPartial || entries[index].role == MessageRole.user;
        final text = isPartial ? partial : entries[index].text;
        final senderLabel = fromUser
            ? l10n.sessionSenderYou
            : l10n.sessionSenderCharacter;
        return Align(
          // Logical direction so RTL locales mirror correctly.
          alignment: fromUser
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Semantics(
            container: true,
            label: senderLabel,
            child: Container(
              margin: EdgeInsetsDirectional.only(bottom: spacing.spaceSm),
              padding: EdgeInsets.symmetric(
                horizontal: spacing.spaceMd,
                vertical: spacing.spaceSm,
              ),
              constraints: BoxConstraints(maxWidth: spacing.spaceHuge * 6),
              decoration: BoxDecoration(
                color: fromUser
                    ? scheme.primaryContainer
                    : scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(spacing.radiusLg),
              ),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: fromUser
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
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
    this.failureCode,
    this.onRetry,
    super.key,
  });

  final SessionPhase phase;
  final bool ttsOn;
  final bool asrOn;

  /// Technical reason on error; localized text always accompanies it.
  final String? failureCode;

  /// Retry the last turn on error (commonRetry); null hides it.
  final VoidCallback? onRetry;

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
      child: Semantics(
        // Announce phase changes (listening/processing/speaking/error/done).
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
            if (phase == SessionPhase.loading ||
                phase == SessionPhase.listening ||
                phase == SessionPhase.processing ||
                phase == SessionPhase.speaking)
              Padding(
                padding: EdgeInsetsDirectional.only(end: spacing.spaceSm),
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
            if (phase == SessionPhase.error && (failureCode != null || onRetry != null))
              Padding(
                padding: EdgeInsets.only(top: spacing.spaceXs),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: spacing.spaceSm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (failureCode != null)
                      Text(
                        failureCode!,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                      ),
                    if (onRetry != null)
                      TextButton(
                        onPressed: onRetry,
                        child: Text(l10n.commonRetry),
                      ),
                  ],
                ),
              ),
          ],
        ),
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
              // Explicit accessible name + tooltip; icon alone is not announced.
              child: Semantics(
                button: true,
                label: listening ? l10n.sessionMicStop : l10n.sessionMicStart,
                child: Tooltip(
                  message: listening
                      ? l10n.sessionMicStop
                      : l10n.sessionMicStart,
                  child: FilledButton(
                    style: FilledButton.styleFrom(shape: const CircleBorder()),
                    onPressed: onMic,
                    // Decorative icon; name comes from Semantics/Tooltip.
                    child: AppIcon(
                      icon: listening ? AppIcons.close : AppIcons.session,
                      size: spacing.spaceXl,
                      color: scheme.onPrimary,
                    ),
                  ),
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


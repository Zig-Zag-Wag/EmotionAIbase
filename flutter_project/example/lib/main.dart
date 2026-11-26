import 'dart:async';

import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

import 'l10n/generated/app_localizations.dart';
import 'teacher_adapters.dart';
import 'teacher_persona.dart';

void main() => runApp(const TeacherExampleApp());

/// Minimal derived app: same foundation, a teacher preset and teaching strategy.
class TeacherExampleApp extends StatelessWidget {
  const TeacherExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TeacherDemoPage(),
    );
  }
}

class TeacherDemoPage extends StatefulWidget {
  const TeacherDemoPage({super.key});

  @override
  State<TeacherDemoPage> createState() => _TeacherDemoPageState();
}

class _TeacherDemoPageState extends State<TeacherDemoPage> {
  Future<TeacherAdapters>? _adapters;
  final TextEditingController _question = TextEditingController();
  StreamSubscription<SessionEvent>? _session;
  String? _reply;

  @override
  void initState() {
    super.initState();
    _adapters = _bootstrap();
  }

  Future<TeacherAdapters> _bootstrap() async {
    final adapters = await TeacherAdapters.create();
    await adapters.characters.upsert(TeacherPersona.card());
    await adapters.habits.save(TeacherPersona.habits());
    return adapters;
  }

  @override
  void dispose() {
    unawaited(_session?.cancel());
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask(TeacherAdapters adapters) async {
    await _session?.cancel();
    final text = _question.text.trim();
    if (text.isEmpty) {
      return;
    }
    final port = adapters.buildSession();
    final now = DateTime.now().microsecondsSinceEpoch;
    _session = port
        .runSession(
          SessionRequest(
            sessionId: 'teacher-$now',
            characterId: TeacherPersona.id,
            initialUserText: text,
          ),
        )
        .listen(
          (event) {
            if (event is SessionReplyReady && mounted) {
              setState(() => _reply = event.reply.text);
            }
          },
          onError: (_) {
            // The scripted local path never throws; keep the UI stable.
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: FutureBuilder<TeacherAdapters>(
        future: _adapters,
        builder: (BuildContext context, AsyncSnapshot<TeacherAdapters> snapshot) {
          if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final adapters = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(l10n.presetLabel(TeacherPersona.card().name)),
                const SizedBox(height: 8),
                Text(l10n.readyLabel),
                const SizedBox(height: 8),
                Text(l10n.strategyLabel),
                const SizedBox(height: 16),
                TextField(
                  controller: _question,
                  decoration: InputDecoration(
                    hintText: l10n.questionHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _ask(adapters),
                  child: Text(l10n.askButton),
                ),
                const SizedBox(height: 16),
                if (_reply != null)
                  Text('${l10n.replyLabel}: $_reply'),
              ],
            ),
          );
        },
      ),
    );
  }
}

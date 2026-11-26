import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:foundation/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Device-backed ASR using `speech_to_text`. Any failure emits a controlled
/// RecognitionFailure so the session page can keep the text-input fallback.
final class DeviceAudioInputPort implements AudioInputPort {
  DeviceAudioInputPort() : _speech = SpeechToText();

  final SpeechToText _speech;
  final StreamController<RecognitionEvent> _events =
      StreamController<RecognitionEvent>.broadcast();

  bool _initialized = false;
  bool _available = false;
  bool _listening = false;

  bool get isListening => _listening;

  @override
  Future<bool> requestPermission() async {
    try {
      if (!_initialized) {
        _available = await _speech.initialize(
          onError: (SpeechRecognitionError error) {
            if (!_events.isClosed) {
              _events.add(RecognitionFailure(error.errorMsg));
            }
          },
        );
        _initialized = true;
      }
      if (!_available) {
        return false;
      }
      return await _speech.hasPermission;
    } on Object {
      return false;
    }
  }

  @override
  Stream<RecognitionEvent> startListening({String? locale}) {
    unawaited(_begin(locale));
    return _events.stream;
  }

  Future<void> _begin(String? locale) async {
    final granted = await requestPermission();
    if (!granted) {
      _listening = false;
      if (!_events.isClosed) {
        _events.add(const RecognitionFailure('permission_denied'));
      }
      return;
    }
    try {
      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (_events.isClosed) {
            return;
          }
          final text = result.recognizedWords;
          if (text.isEmpty) {
            return;
          }
          _events.add(
            result.finalResult
                ? RecognitionFinal(text)
                : RecognitionPartial(text),
          );
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          localeId: locale ?? 'en_US',
        ),
      );
      _listening = true;
    } on Object catch (error) {
      _listening = false;
      if (!_events.isClosed) {
        _events.add(RecognitionFailure('$error'));
      }
    }
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } on Object {
      // Stop is best-effort; the UI already returned to idle.
    }
  }

  Future<void> dispose() async {
    _listening = false;
    try {
      await _speech.cancel();
    } on Object {
      // Ignore plugin disposal failures.
    }
    if (!_events.isClosed) {
      await _events.close();
    }
  }
}

/// Device-backed TTS using `flutter_tts`. Speak failures are swallowed so the
/// scripted text reply still completes the chain (degrade to text-only).
final class DeviceAudioOutputPort implements AudioOutputPort {
  DeviceAudioOutputPort() : _tts = FlutterTts();

  final FlutterTts _tts;

  @override
  Future<void> speak(VoiceUtterance utterance) async {
    try {
      final rate = _param(utterance.timbre.params, 'rate', 1.0);
      final pitch = _param(utterance.timbre.params, 'pitch', 1.0);
      final language = utterance.locale != null &&
              utterance.locale!.toLowerCase().startsWith('zh')
          ? 'zh_CN'
          : 'en_US';
      await _tts.setLanguage(language);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch);
      await _tts.speak(utterance.text);
    } on Object {
      // Text-only degradation: never break the session on audio failure.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      // Ignore plugin stop failures.
    }
  }

  static double _param(Map<String, Object?>? params, String key, double fallback) {
    final raw = params?[key];
    if (raw is num) {
      return raw.toDouble();
    }
    return fallback;
  }
}

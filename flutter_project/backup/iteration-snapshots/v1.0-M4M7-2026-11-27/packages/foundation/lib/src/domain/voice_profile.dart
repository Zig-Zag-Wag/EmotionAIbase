/// Voice identity (timbre) and speaking style (tone) are stored independently.
final class VoiceProfile {
  const VoiceProfile({
    required this.id,
    required this.characterId,
    required this.voiceId,
    this.voiceParams,
    required this.toneId,
    this.toneParams,
  });

  final String id;
  final String characterId;
  final String voiceId;
  final Map<String, Object?>? voiceParams;
  final String toneId;
  final Map<String, Object?>? toneParams;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'characterId': characterId,
        'voiceId': voiceId,
        if (voiceParams != null) 'voiceParams': voiceParams,
        'toneId': toneId,
        if (toneParams != null) 'toneParams': toneParams,
      };

  factory VoiceProfile.fromJson(Map<String, Object?> json) {
    return VoiceProfile(
      id: json['id'] as String,
      characterId: json['characterId'] as String,
      voiceId: json['voiceId'] as String,
      voiceParams: _readParams(json['voiceParams']),
      toneId: json['toneId'] as String,
      toneParams: _readParams(json['toneParams']),
    );
  }

  static Map<String, Object?>? _readParams(Object? raw) {
    if (raw == null) {
      return null;
    }
    return Map<String, Object?>.from(raw as Map<Object?, Object?>);
  }
}

/// Resolved timbre used by the audio output port.
final class TimbreProfile {
  const TimbreProfile({
    required this.id,
    required this.label,
    this.params,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final Map<String, Object?>? params;
  final bool isDefault;
}

/// Resolved tone used by both reply generation and audio output.
final class ToneProfile {
  const ToneProfile({
    required this.id,
    required this.label,
    this.params,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final Map<String, Object?>? params;
  final bool isDefault;
}

/// Text plus resolved voice settings handed to the audio output port.
final class VoiceUtterance {
  const VoiceUtterance({
    required this.text,
    required this.timbre,
    required this.tone,
    this.locale,
  });

  final String text;
  final TimbreProfile timbre;
  final ToneProfile tone;
  final String? locale;
}

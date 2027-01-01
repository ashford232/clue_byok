
class TtsSettings {
  final String language;
  final double speechRate;
  final double pitch;
  final double volume;

  const TtsSettings({
    this.language = 'en-US',
    this.speechRate = 0.5,
    this.pitch = 1.0,
    this.volume = 1.0,
  });

  TtsSettings copyWith({
    String? language,
    double? speechRate,
    double? pitch,
    double? volume,
  }) {
    return TtsSettings(
      language: language ?? this.language,
      speechRate: speechRate ?? this.speechRate,
      pitch: pitch ?? this.pitch,
      volume: volume ?? this.volume,
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language,
    'speechRate': speechRate,
    'pitch': pitch,
    'volume': volume,
  };

  factory TtsSettings.fromJson(Map<String, dynamic> json) {
    return TtsSettings(
      language: json['language'] ?? 'en-US',
      speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.5,
      pitch: (json['pitch'] as num?)?.toDouble() ?? 1.0,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

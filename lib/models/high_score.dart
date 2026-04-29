class HighScore {
  HighScore({
    required this.name,
    required this.score,
    required this.wave,
    required this.dateIso,
    this.version = 1,
  });

  final String name;
  final int score;
  final int wave;
  final String dateIso;
  final int version;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'score': score,
        'wave': wave,
        'dateIso': dateIso,
        'version': version,
      };

  factory HighScore.fromJson(Map<String, dynamic> json) {
    final version = json['version'] as int? ?? 1;
    return HighScore(
      name: json['name'] as String? ?? '???',
      score: json['score'] as int? ?? 0,
      wave: json['wave'] as int? ?? 1,
      dateIso: json['dateIso'] as String? ??
          DateTime.fromMillisecondsSinceEpoch(0).toIso8601String(),
      version: version,
    );
  }
}

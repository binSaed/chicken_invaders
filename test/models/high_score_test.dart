import 'package:chicken_invaders/models/high_score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HighScore', () {
    test('round-trips JSON with version', () {
      final score = HighScore(
        name: 'AAA',
        score: 1500,
        wave: 12,
        dateIso: DateTime(2026, 4, 29).toIso8601String(),
      );
      final json = score.toJson();
      expect(json['version'], 1);
      final back = HighScore.fromJson(json);
      expect(back.name, 'AAA');
      expect(back.score, 1500);
      expect(back.wave, 12);
      expect(back.version, 1);
    });

    test('migration shim defaults missing fields', () {
      final score = HighScore.fromJson(<String, dynamic>{
        'name': 'BBB',
        'score': 100,
      });
      expect(score.wave, 1);
      expect(score.version, 1);
      expect(score.dateIso, isNotEmpty);
    });
  });
}

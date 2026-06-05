import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_tracker/core/utils/score_calculator.dart';

void main() {
  test('daily score calculates correctly', () {
    final score = ScoreCalculator.dailyScore(
      prayersCompleted: 3,
      quranDone: true,
      dhikrDone: false,
      relapseCount: 1,
    );
    expect(score, 65);
  });
}

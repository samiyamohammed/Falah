import '../constants/score_weights.dart';

class ScoreCalculator {
  static int dailyScore({
    required int prayersCompleted,
    required bool quranDone,
    required bool dhikrDone,
    required int relapseCount,
    bool isOnPeriod = false,
  }) {
    final int good;
    if (isOnPeriod) {
      // Prayer & fasting exempt — Quran + dhikr only, with base mercy credit
      good = 40 +
          (quranDone ? 35 : 0) +
          (dhikrDone ? 25 : 0);
    } else {
      good = (prayersCompleted * ScoreWeights.prayerPoints) +
          (quranDone ? ScoreWeights.quranPoints : 0) +
          (dhikrDone ? ScoreWeights.dhikrPoints : 0);
    }
    final penalty = relapseCount * ScoreWeights.relapsePenalty;
    return (good - penalty).clamp(0, ScoreWeights.maxScore);
  }

  static int averageScore(List<int> scores) {
    if (scores.isEmpty) return 0;
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }
}

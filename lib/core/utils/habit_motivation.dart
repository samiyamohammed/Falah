class HabitMotivation {
  static String streakMessage(int streak) {
    if (streak == 0) {
      return 'Every victory starts with one honest day. Mark today on your calendar.';
    }
    if (streak == 1) {
      return 'Day one complete. The hardest step is beginning — keep going.';
    }
    if (streak < 7) {
      return '$streak days strong. Small steps, big reward with Allah.';
    }
    if (streak < 30) {
      return '$streak days clean! Your consistency is building something beautiful.';
    }
    return 'MashaAllah — $streak days! You are becoming the person you want to be.';
  }

  static String cleanDayMessage(int streak) {
    if (streak == 1) {
      return 'You chose strength today. One day at a time — this is how change happens.';
    }
    if (streak >= 7) {
      return 'Another day won! $streak days of discipline. Allah sees your effort.';
    }
    return 'You stayed strong today. Be genuinely proud — this matters.';
  }

  static String failureMessage() {
    return 'This day was hard, and that is okay. It does not erase your progress. '
        'Repent sincerely, learn what triggered it, and return tomorrow with hope.';
  }

  static String listSubtitle(int streak, double monthRate) {
    if (streak > 0) {
      return '$streak day streak · ${(monthRate * 100).round()}% clean this month';
    }
    return '${(monthRate * 100).round()}% clean this month — log today to begin';
  }

  static String todayPrompt() {
    return 'How was today? Be honest with yourself — Allah already knows, '
        'and honesty is the first step to freedom.';
  }

  static String monthCelebration(double rate) {
    if (rate >= 0.9) {
      return 'An incredible month. You are fighting with courage.';
    }
    if (rate >= 0.7) {
      return 'Solid progress this month. Keep building on what works.';
    }
    if (rate >= 0.4) {
      return 'You are showing up. Every clean day is a victory worth celebrating.';
    }
    return 'Recovery is not linear. Each honest log brings you closer to change.';
  }
}

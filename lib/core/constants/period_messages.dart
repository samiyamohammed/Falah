class PeriodMessages {
  static const bannerTitle = 'Worship pause — Hayd';
  static const bannerBody =
      'Allah has excused you from prayer and fasting during this time. '
      'Focus on dhikr, Quran, and gentle self-care.';

  static const prayerPage =
      'Salah is not required during menstruation. This is a mercy from Allah — '
      'there is no sin, and no qadha prayer is owed for these days.';

  static const fastingPage =
      'Fasting is not required during menstruation. If Ramadan fasts are missed, '
      'make them up after your cycle ends.';

  static const scoreNote =
      'Your score today reflects Quran & dhikr — prayer and fasting are exempt.';

  static String dayMessage(int day) =>
      'Day $day of your cycle. Rest, make dhikr, and be gentle with yourself.';

  static String daysUntilNext(int days) => days == 0
      ? 'Your next cycle may start today'
      : 'Next cycle expected in ~$days days';

  static const startConfirm =
      'Log period start? Prayer and fasting tracking will pause automatically.';
  static const endConfirm =
      'Log period end? Worship tracking will resume normally.';
}

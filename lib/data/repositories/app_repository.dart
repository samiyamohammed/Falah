import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/prayer_time_helper.dart';
import '../../core/utils/score_calculator.dart';
import '../models/bad_habit.dart';
import '../../core/utils/habit_motivation.dart';
import '../../core/utils/habit_streak_calculator.dart';
import '../../core/utils/period_helper.dart';
import '../models/period_models.dart';
import '../models/daily_log.dart';
import '../models/enums.dart';
import '../models/other_models.dart';
import '../models/prayer_entry.dart';
import '../models/reflection_entry.dart';
import '../local/storage_service.dart';

class AppRepository {
  AppRepository(this._storage);

  final StorageService _storage;
  final _uuid = const Uuid();
  Map<String, dynamic>? _motivationData;

  static const _settingsKey = 'settings';
  static const _habitsKey = 'habits';
  static const _relapsesKey = 'relapses';
  static const _qadhaKey = 'qadha';
  static const _sadaqahKey = 'sadaqah';
  static const _goalsKey = 'jannah_goals';
  static const _achievementsKey = 'achievements';
  static const _profileKey = 'consistency_profile';
  static const _istighfarPrefix = 'istighfar_';

  Future<void> loadMotivationAsset() async {
    final raw = await rootBundle.loadString('assets/data/motivation.json');
    _motivationData = jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<UserSettings> getSettings() async {
    final json = _storage.getJson(_settingsKey);
    if (json == null) return const UserSettings();
    return UserSettings.fromJson(json);
  }

  Future<void> saveSettings(UserSettings settings) =>
      _storage.putJson(_settingsKey, settings.toJson());

  String _dailyKey(String dateKey) => 'daily_$dateKey';

  Future<DailyLog> getOrCreateDailyLog(DateTime date) async {
    final key = AppDateUtils.dateKey(date);
    final existing = _storage.getJson(_dailyKey(key));
    if (existing != null) return DailyLog.fromJson(existing);

    final settings = await getSettings();
    final prayers = await _buildPrayersWithTimes(date, settings);

    final log = DailyLog(
      dateKey: key,
      date: AppDateUtils.startOfDay(date),
      prayers: prayers,
      quran: QuranDayLog(goalPages: settings.quranDailyGoalPages),
    );
    await saveDailyLog(log);
    return log;
  }

  Future<List<PrayerEntry>> _buildPrayersWithTimes(
    DateTime date,
    UserSettings settings,
  ) async {
    final entries = PrayerEntry.defaultEntries();
    if (settings.latitude == null || settings.longitude == null) {
      return entries;
    }
    final times = PrayerTimeHelper.compute(
      latitude: settings.latitude!,
      longitude: settings.longitude!,
      date: date,
    );
    final map = PrayerTimeHelper.toMap(times);
    return entries
        .map(
          (e) => e.copyWith(scheduledAt: map[e.name.key]),
        )
        .toList();
  }

  Future<void> saveDailyLog(DailyLog log) async {
    final onPeriod = await isOnPeriod(log.date);
    final updated = log.copyWith(
      dailyScore: ScoreCalculator.dailyScore(
        prayersCompleted: log.prayersCompleted,
        quranDone: log.quran.goalMet,
        dhikrDone: log.dhikr.goalMet,
        relapseCount: log.relapseCount,
        isOnPeriod: onPeriod,
      ),
    );
    await _storage.putJson(_dailyKey(log.dateKey), updated.toJson());
    await _checkAchievements(updated);
  }

  Future<DailyLog> updatePrayer({
    required DateTime date,
    required PrayerName name,
    bool? completed,
    bool? onTime,
    bool? inCongregation,
  }) async {
    if (await isOnPeriod(date)) {
      return getOrCreateDailyLog(date);
    }
    final log = await getOrCreateDailyLog(date);
    final prayers = log.prayers.map((p) {
      if (p.name != name) return p;
      return p.copyWith(
        completed: completed ?? p.completed,
        onTime: onTime ?? p.onTime,
        inCongregation: inCongregation ?? p.inCongregation,
        completedAt: (completed ?? p.completed) ? DateTime.now() : null,
      );
    }).toList();
    final updated = log.copyWith(prayers: prayers);
    await saveDailyLog(updated);
    return updated;
  }

  Future<DailyLog> updateQuran({
    required DateTime date,
    int? pagesRead,
    int? goalPages,
    List<String>? surahsCompleted,
  }) async {
    final log = await getOrCreateDailyLog(date);
    final quran = log.quran.copyWith(
      pagesRead: pagesRead,
      goalPages: goalPages,
      surahsCompleted: surahsCompleted,
    );
    final updated = log.copyWith(quran: quran);
    await saveDailyLog(updated);
    return updated;
  }

  Future<DailyLog> updateDhikr({
    required DateTime date,
    bool? morningAdhkar,
    bool? eveningAdhkar,
    int? customCount,
  }) async {
    final log = await getOrCreateDailyLog(date);
    final dhikr = log.dhikr.copyWith(
      morningAdhkar: morningAdhkar,
      eveningAdhkar: eveningAdhkar,
      customCount: customCount,
    );
    final updated = log.copyWith(dhikr: dhikr);
    await saveDailyLog(updated);
    return updated;
  }

  Future<List<DailyLog>> getLogsInRange(DateTime start, DateTime end) async {
    final logs = <DailyLog>[];
    var current = AppDateUtils.startOfDay(start);
    final last = AppDateUtils.startOfDay(end);
    while (!current.isAfter(last)) {
      logs.add(await getOrCreateDailyLog(current));
      current = current.add(const Duration(days: 1));
    }
    return logs;
  }

  Future<int> getPrayerStreak() async {
    var streak = 0;
    var date = DateTime.now();
    while (true) {
      final log = await getOrCreateDailyLog(date);
      if (log.prayersCompleted == 5) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<int> getFajrStreak() async {
    var streak = 0;
    var date = DateTime.now();
    while (true) {
      final log = await getOrCreateDailyLog(date);
      final fajr = log.prayers.firstWhere((p) => p.name == PrayerName.fajr);
      if (fajr.completed) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<MotivationContent> getDailyMotivation(DateTime date) async {
    _motivationData ??= jsonDecode(
      await rootBundle.loadString('assets/data/motivation.json'),
    ) as Map<String, dynamic>;

    final seed = AppDateUtils.dateKey(date).hashCode;
    final rng = Random(seed);
    final verses = _motivationData!['verses'] as List<dynamic>;
    final hadiths = _motivationData!['hadiths'] as List<dynamic>;
    final quotes = _motivationData!['quotes'] as List<dynamic>;

    final verse = verses[rng.nextInt(verses.length)] as Map<String, dynamic>;
    final hadith = hadiths[rng.nextInt(hadiths.length)] as Map<String, dynamic>;
    final quote = quotes[rng.nextInt(quotes.length)] as Map<String, dynamic>;

    return MotivationContent(
      verseText: verse['text'] as String,
      verseReference: verse['reference'] as String,
      hadithText: hadith['text'] as String,
      hadithReference: hadith['reference'] as String,
      quoteText: quote['text'] as String,
      quoteAuthor: quote['author'] as String,
    );
  }

  String getRandomRelapseReminder() {
    final reminders =
        (_motivationData?['relapseReminders'] as List<dynamic>?) ?? [];
    if (reminders.isEmpty) {
      return "Allah's mercy is greater than your mistakes. Repent sincerely and continue.";
    }
    return reminders[Random().nextInt(reminders.length)] as String;
  }

  String _habitDaysKey(String habitId) => 'habit_days_$habitId';

  Future<List<BadHabit>> getHabits() async {
    return _storage
        .getJsonList(_habitsKey)
        .map(BadHabit.fromJson)
        .where((h) => h.isActive)
        .toList();
  }

  Future<BadHabit?> getHabit(String habitId) async {
    final habits = await getHabits();
    return habits.where((h) => h.id == habitId).firstOrNull;
  }

  Future<List<HabitDayLog>> getHabitDayLogs(String habitId) async {
    return _storage
        .getJsonList(_habitDaysKey(habitId))
        .map(HabitDayLog.fromJson)
        .toList();
  }

  Future<Map<String, HabitDayLog>> getHabitDayMap(String habitId) async {
    final logs = await getHabitDayLogs(habitId);
    return {for (final l in logs) l.dateKey: l};
  }

  Future<({int clean, int failed, double rate})> getHabitMonthStats(
    String habitId,
    DateTime month,
  ) async {
    final logs = await getHabitDayLogs(habitId);
    return HabitStreakCalculator.monthStats(logs, month);
  }

  Future<List<HabitSummary>> getHabitSummaries() async {
    final habits = await getHabits();
    final now = DateTime.now();
    final summaries = <HabitSummary>[];

    for (final habit in habits) {
      final logs = await getHabitDayLogs(habit.id);
      final stats = HabitStreakCalculator.monthStats(logs, now);
      final recent = <HabitDayLog?>[];
      for (var i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final key = AppDateUtils.dateKey(day);
        recent.add(logs.where((l) => l.dateKey == key).firstOrNull);
      }
      summaries.add(
        HabitSummary(
          habit: habit,
          recentDays: recent,
          monthCleanRate: stats.rate,
          monthCleanCount: stats.clean,
          monthFailedCount: stats.failed,
          encouragement: HabitMotivation.streakMessage(habit.currentStreak),
        ),
      );
    }
    return summaries;
  }

  Future<BadHabit> createHabit(String name) async {
    final habit = BadHabit(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
    final all = _storage.getJsonList(_habitsKey);
    all.add(habit.toJson());
    await _storage.putJsonList(_habitsKey, all);
    return habit;
  }

  Future<({HabitDayLog log, BadHabit habit, String? message})> setHabitDay({
    required String habitId,
    required DateTime date,
    required HabitDayStatus status,
    String? notes,
  }) async {
    final day = AppDateUtils.startOfDay(date);
    if (day.isAfter(AppDateUtils.startOfDay(DateTime.now()))) {
      throw Exception('Cannot log future days');
    }

    final dateKey = AppDateUtils.dateKey(day);
    final logs = _storage.getJsonList(_habitDaysKey(habitId));
    final existingIndex = logs.indexWhere(
      (l) => l['dateKey'] == dateKey,
    );

    final wasFailed = existingIndex >= 0 &&
        logs[existingIndex]['status'] == HabitDayStatus.failed.name;

    final log = HabitDayLog(
      dateKey: dateKey,
      status: status,
      notes: notes,
      loggedAt: DateTime.now(),
    );

    if (existingIndex >= 0) {
      logs[existingIndex] = log.toJson();
    } else {
      logs.add(log.toJson());
    }
    await _storage.putJsonList(_habitDaysKey(habitId), logs);

    if (status == HabitDayStatus.failed && !wasFailed) {
      final reminder = getRandomRelapseReminder();
      final relapse = HabitRelapse(
        id: _uuid.v4(),
        habitId: habitId,
        occurredAt: day,
        triggerNotes: notes,
        supportiveReminder: reminder,
      );
      final relapses = _storage.getJsonList(_relapsesKey);
      relapses.add(relapse.toJson());
      await _storage.putJsonList(_relapsesKey, relapses);

      if (dateKey == AppDateUtils.dateKey(DateTime.now())) {
        final today = await getOrCreateDailyLog(DateTime.now());
        await saveDailyLog(
          today.copyWith(relapseCount: today.relapseCount + 1),
        );
      }
    }

    final habit = await _recalculateHabitStreaks(habitId);
    final message = status == HabitDayStatus.clean
        ? HabitMotivation.cleanDayMessage(habit.currentStreak)
        : '${HabitMotivation.failureMessage()}\n\n${getRandomRelapseReminder()}';

    return (log: log, habit: habit, message: message);
  }

  Future<BadHabit> _recalculateHabitStreaks(String habitId) async {
    final all = _storage.getJsonList(_habitsKey).map(BadHabit.fromJson).toList();
    final index = all.indexWhere((h) => h.id == habitId);
    if (index == -1) throw Exception('Habit not found');

    final logs = await getHabitDayLogs(habitId);
    final streaks = HabitStreakCalculator.computeStreaks(logs);
    final lastFail = logs
        .where((l) => l.status == HabitDayStatus.failed)
        .map((l) => DateTime.parse(l.dateKey))
        .fold<DateTime?>(
          null,
          (prev, d) => prev == null || d.isAfter(prev) ? d : prev,
        );

    final updated = all[index].copyWith(
      currentStreak: streaks.current,
      longestStreak: streaks.longest > all[index].longestStreak
          ? streaks.longest
          : all[index].longestStreak,
      lastRelapseAt: lastFail,
    );
    all[index] = updated;
    await _storage.putJsonList(_habitsKey, all.map((h) => h.toJson()).toList());
    return updated;
  }

  Future<void> clearHabitDay(String habitId, DateTime date) async {
    final dateKey = AppDateUtils.dateKey(date);
    final logs = _storage.getJsonList(_habitDaysKey(habitId));
    logs.removeWhere((l) => l['dateKey'] == dateKey);
    await _storage.putJsonList(_habitDaysKey(habitId), logs);
    await _recalculateHabitStreaks(habitId);
  }

  Future<BadHabit> recordRelapse({
    required String habitId,
    String? notes,
  }) async {
    final result = await setHabitDay(
      habitId: habitId,
      date: DateTime.now(),
      status: HabitDayStatus.failed,
      notes: notes,
    );
    return result.habit;
  }

  Future<void> seedDefaultHabits() async {
    final existing = _storage.getJsonList(_habitsKey);
    if (existing.isNotEmpty) return;
    final defaults = ['Music', 'Excessive social media', 'Backbiting'];
    for (final name in defaults) {
      await createHabit(name);
    }
  }

  Future<ReflectionEntry?> getReflection(String dateKey) async {
    final json = _storage.getJson('reflection_$dateKey');
    if (json == null) return null;
    return ReflectionEntry.fromJson(json);
  }

  Future<void> saveReflection(ReflectionEntry entry) =>
      _storage.putJson('reflection_${entry.dateKey}', entry.toJson());

  Future<List<ReflectionEntry>> getAllReflections() async {
    return _storage
        .keysWithPrefix('reflection_')
        .map((k) => ReflectionEntry.fromJson(_storage.getJson(k)!))
        .toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
  }

  Future<int> getIstighfarCount(DateTime date) async {
    final key = '$_istighfarPrefix${AppDateUtils.dateKey(date)}';
    return _storage.getJson(key)?['count'] as int? ?? 0;
  }

  Future<int> incrementIstighfar(DateTime date) async {
    final key = '$_istighfarPrefix${AppDateUtils.dateKey(date)}';
    final count = await getIstighfarCount(date) + 1;
    await _storage.putJson(key, {'count': count});
    return count;
  }

  Future<FastingLog> getFastingLog(DateTime date) async {
    final key = 'fasting_${AppDateUtils.dateKey(date)}';
    final json = _storage.getJson(key);
    if (json != null) return FastingLog.fromJson(json);
    return FastingLog(dateKey: AppDateUtils.dateKey(date));
  }

  Future<void> saveFastingLog(FastingLog log) async {
    final date = DateTime.parse(log.dateKey);
    if (await isOnPeriod(date)) {
      await _storage.putJson(
        'fasting_${log.dateKey}',
        FastingLog(
          dateKey: log.dateKey,
          fasted: false,
          type: log.type,
          notes: log.notes,
        ).toJson(),
      );
      return;
    }
    await _storage.putJson('fasting_${log.dateKey}', log.toJson());
  }

  static const _fastingQadhaProfileKey = 'fasting_qadha_profile';
  static const _fastingQadhaCompletionsKey = 'fasting_qadha_completions';

  Future<FastingQadhaProfile> getFastingQadhaProfile() async {
    final json = _storage.getJson(_fastingQadhaProfileKey);
    if (json == null) return const FastingQadhaProfile();
    return FastingQadhaProfile.fromJson(json);
  }

  Future<void> saveFastingQadhaProfile(FastingQadhaProfile profile) =>
      _storage.putJson(_fastingQadhaProfileKey, profile.toJson());

  Future<List<FastingQadhaCompletion>> getFastingQadhaCompletions() async {
    return _storage
        .getJsonList(_fastingQadhaCompletionsKey)
        .map(FastingQadhaCompletion.fromJson)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<FastingQadhaCompletion> markFastingQadhaComplete({
    DateTime? date,
    String? notes,
  }) async {
    final profile = await getFastingQadhaProfile();
    final completions = await getFastingQadhaCompletions();
    if (profile.daysOwed > 0 && completions.length >= profile.daysOwed) {
      throw Exception('All qadha fasts already completed');
    }
    final fastDate = date ?? DateTime.now();

    final completion = FastingQadhaCompletion(
      id: _uuid.v4(),
      date: fastDate,
      notes: notes,
    );
    completions.insert(0, completion);
    await _storage.putJsonList(
      _fastingQadhaCompletionsKey,
      completions.map((c) => c.toJson()).toList(),
    );

    final dateKey = AppDateUtils.dateKey(fastDate);
    await saveFastingLog(
      FastingLog(
        dateKey: dateKey,
        fasted: true,
        type: FastingType.qadha,
        notes: notes ?? 'Ramadan qadha',
      ),
    );

    return completion;
  }

  Future<void> setFastingQadhaDaysOwed({
    required int days,
    int? ramadanYear,
    String? notes,
  }) async {
    final profile = FastingQadhaProfile(
      daysOwed: days,
      ramadanYear: ramadanYear ?? DateTime.now().year - 1,
      notes: notes,
      updatedAt: DateTime.now(),
    );
    await saveFastingQadhaProfile(profile);
  }

  static const _periodSettingsKey = 'period_settings';
  static const _periodCyclesKey = 'period_cycles';

  Future<PeriodSettings> getPeriodSettings() async {
    final json = _storage.getJson(_periodSettingsKey);
    if (json == null) return const PeriodSettings();
    return PeriodSettings.fromJson(json);
  }

  Future<void> savePeriodSettings(PeriodSettings settings) =>
      _storage.putJson(_periodSettingsKey, settings.toJson());

  Future<List<PeriodCycle>> getPeriodCycles() async {
    return _storage
        .getJsonList(_periodCyclesKey)
        .map(PeriodCycle.fromJson)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  Future<bool> isOnPeriod(DateTime date) async {
    final cycles = await getPeriodCycles();
    final settings = await getPeriodSettings();
    return PeriodHelper.isOnPeriod(date, cycles, settings);
  }

  Future<PeriodStatus> getPeriodStatus([DateTime? forDate]) async {
    final date = forDate ?? DateTime.now();
    final cycles = await getPeriodCycles();
    final settings = await getPeriodSettings();
    final onPeriod = PeriodHelper.isOnPeriod(date, cycles, settings);
    final active = PeriodHelper.activeCycle(cycles, settings);
    final predicted = PeriodHelper.predictNextPeriodStart(cycles, settings);
    int? daysUntil;
    if (predicted != null && !onPeriod) {
      final raw = predicted.difference(AppDateUtils.startOfDay(date)).inDays;
      daysUntil = raw < 0 ? 0 : raw;
    }

    return PeriodStatus(
      isOnPeriod: onPeriod,
      activeCycle: onPeriod ? active : null,
      currentDay: onPeriod
          ? PeriodHelper.currentDayOfCycle(active, date)
          : null,
      predictedNextStart: predicted,
      daysUntilNext: daysUntil,
      settings: settings,
    );
  }

  Future<PeriodCycle> startPeriod({DateTime? date}) async {
    final cycles = await getPeriodCycles();
    final ongoing = cycles.where((c) => c.endDate == null).toList();
    if (ongoing.isNotEmpty) {
      throw Exception('A period is already active. End it first.');
    }

    final start = AppDateUtils.startOfDay(date ?? DateTime.now());
    final cycle = PeriodCycle(
      id: _uuid.v4(),
      startDate: start,
    );
    cycles.insert(0, cycle);
    await _storage.putJsonList(
      _periodCyclesKey,
      cycles.map((c) => c.toJson()).toList(),
    );

    final log = await getOrCreateDailyLog(start);
    await saveDailyLog(log);
    return cycle;
  }

  Future<PeriodCycle> endPeriod({DateTime? date}) async {
    final cycles = await getPeriodCycles();
    final index = cycles.indexWhere((c) => c.endDate == null);
    if (index == -1) throw Exception('No active period to end.');

    final end = AppDateUtils.startOfDay(date ?? DateTime.now());
    final updated = cycles[index].copyWith(endDate: end);
    cycles[index] = updated;
    await _storage.putJsonList(
      _periodCyclesKey,
      cycles.map((c) => c.toJson()).toList(),
    );

    final avgCycle = PeriodHelper.computeAverageCycleLength(cycles);
    if (cycles.where((c) => c.endDate != null).length >= 2) {
      final settings = await getPeriodSettings();
      await savePeriodSettings(
        settings.copyWith(averageCycleLength: avgCycle),
      );
    }

    final log = await getOrCreateDailyLog(end);
    await saveDailyLog(log);
    return updated;
  }

  Future<void> recalculateScoresForPeriodDays() async {
    final cycles = await getPeriodCycles();
    final settings = await getPeriodSettings();
    for (final cycle in cycles) {
      var current = AppDateUtils.startOfDay(cycle.startDate);
      final end = AppDateUtils.startOfDay(
        cycle.endDate ?? DateTime.now(),
      );
      while (!current.isAfter(end)) {
        if (PeriodHelper.isOnPeriod(current, cycles, settings)) {
          final log = await getOrCreateDailyLog(current);
          await saveDailyLog(log);
        }
        current = current.add(const Duration(days: 1));
      }
    }
  }

  Future<List<SadaqahLog>> getSadaqahLogs() async =>
      _storage.getJsonList(_sadaqahKey).map(SadaqahLog.fromJson).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> addSadaqah(SadaqahLog log) async {
    final logs = await getSadaqahLogs();
    logs.insert(0, log);
    await _storage.putJsonList(_sadaqahKey, logs.map((l) => l.toJson()).toList());
  }

  Future<List<QadhaDebt>> getQadhaDebts() async =>
      _storage.getJsonList(_qadhaKey).map(QadhaDebt.fromJson).toList();

  Future<void> addQadhaDebt(QadhaDebt debt) async {
    final debts = await getQadhaDebts();
    debts.add(debt);
    await _storage.putJsonList(_qadhaKey, debts.map((d) => d.toJson()).toList());
  }

  Future<void> repayQadha(String debtId) async {
    final debts = await getQadhaDebts();
    final index = debts.indexWhere((d) => d.id == debtId);
    if (index == -1) return;
    final debt = debts[index];
    if (debt.owedCount <= 1) {
      debts.removeAt(index);
    } else {
      debts[index] = QadhaDebt(
        id: debt.id,
        prayer: debt.prayer,
        owedCount: debt.owedCount - 1,
        reason: debt.reason,
        createdAt: debt.createdAt,
      );
    }
    await _storage.putJsonList(_qadhaKey, debts.map((d) => d.toJson()).toList());
  }

  Future<List<JannahGoal>> getJannahGoals() async =>
      _storage.getJsonList(_goalsKey).map(JannahGoal.fromJson).toList();

  Future<void> saveJannahGoal(JannahGoal goal) async {
    final goals = await getJannahGoals();
    final index = goals.indexWhere((g) => g.id == goal.id);
    if (index >= 0) {
      goals[index] = goal;
    } else {
      goals.add(goal);
    }
    await _storage.putJsonList(_goalsKey, goals.map((g) => g.toJson()).toList());
  }

  Future<List<Achievement>> getAchievements() async {
    final stored = _storage.getJsonList(_achievementsKey);
    if (stored.isEmpty) {
      final defaults = _defaultAchievements();
      await _storage.putJsonList(
        _achievementsKey,
        defaults.map((a) => a.toJson()).toList(),
      );
      return defaults;
    }
    return stored.map(Achievement.fromJson).toList();
  }

  List<Achievement> _defaultAchievements() => [
        const Achievement(
          key: 'fajr_7_streak',
          title: '7 Days of Fajr',
          description: 'Prayed Fajr for 7 consecutive days',
          requiredValue: 7,
        ),
        const Achievement(
          key: 'quran_30_streak',
          title: '30 Days Quran Streak',
          description: 'Met your Quran goal for 30 days',
          requiredValue: 30,
        ),
        const Achievement(
          key: 'full_week_5_prayers',
          title: 'Full Week of 5 Prayers',
          description: 'Completed all 5 prayers for 7 days',
          requiredValue: 7,
        ),
        const Achievement(
          key: 'no_music_30',
          title: 'No Music for 30 Days',
          description: 'Stayed clean from music for 30 days',
          requiredValue: 30,
        ),
      ];

  Future<void> _checkAchievements(DailyLog log) async {
    final achievements = await getAchievements();
    final fajrStreak = await getFajrStreak();
    final prayerStreak = await getPrayerStreak();
    final habits = await getHabits();
    final music = habits.where((h) => h.name.toLowerCase() == 'music').firstOrNull;

    final updated = achievements.map((a) {
      if (a.isUnlocked) return a;
      switch (a.key) {
        case 'fajr_7_streak':
          if (fajrStreak >= 7) return a.copyWith(unlockedAt: DateTime.now());
        case 'full_week_5_prayers':
          if (prayerStreak >= 7) return a.copyWith(unlockedAt: DateTime.now());
        case 'no_music_30':
          if (music != null && music.currentStreak >= 30) {
            return a.copyWith(unlockedAt: DateTime.now());
          }
      }
      return a;
    }).toList();

    await _storage.putJsonList(
      _achievementsKey,
      updated.map((a) => a.toJson()).toList(),
    );

    final profile = await getConsistencyProfile();
    final xp = log.dailyScore;
    final newXp = profile.totalXp + xp;
    await saveConsistencyProfile(
      profile.copyWith(
        totalXp: newXp,
        consistencyLevel: 1 + (newXp ~/ 500),
      ),
    );
  }

  Future<ConsistencyProfile> getConsistencyProfile() async {
    final json = _storage.getJson(_profileKey);
    if (json == null) return const ConsistencyProfile();
    return ConsistencyProfile.fromJson(json);
  }

  Future<void> saveConsistencyProfile(ConsistencyProfile profile) =>
      _storage.putJson(_profileKey, profile.toJson());

  Future<Map<String, int>> getScoreSummary() async {
    final now = DateTime.now();
    final weekStart = AppDateUtils.startOfWeek(now);
    final monthStart = AppDateUtils.startOfMonth(now);

    final weekLogs = await getLogsInRange(weekStart, now);
    final monthLogs = await getLogsInRange(monthStart, now);
    final today = await getOrCreateDailyLog(now);

    return {
      'today': today.dailyScore,
      'weekly': ScoreCalculator.averageScore(
        weekLogs.map((l) => l.dailyScore).toList(),
      ),
      'monthly': ScoreCalculator.averageScore(
        monthLogs.map((l) => l.dailyScore).toList(),
      ),
    };
  }

  Future<List<int>> getWeeklyTrend() async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 6));
    final logs = await getLogsInRange(start, now);
    return logs.map((l) => l.dailyScore).toList();
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final iterator = this.iterator;
    if (iterator.moveNext()) return iterator.current;
    return null;
  }
}

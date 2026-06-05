import 'prayer_entry.dart';

class QuranDayLog {
  const QuranDayLog({
    this.pagesRead = 0,
    this.goalPages = 2,
    this.surahsCompleted = const [],
  });

  final int pagesRead;
  final int goalPages;
  final List<String> surahsCompleted;

  bool get goalMet => pagesRead >= goalPages;

  QuranDayLog copyWith({
    int? pagesRead,
    int? goalPages,
    List<String>? surahsCompleted,
  }) {
    return QuranDayLog(
      pagesRead: pagesRead ?? this.pagesRead,
      goalPages: goalPages ?? this.goalPages,
      surahsCompleted: surahsCompleted ?? this.surahsCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'pagesRead': pagesRead,
        'goalPages': goalPages,
        'surahsCompleted': surahsCompleted,
      };

  factory QuranDayLog.fromJson(Map<String, dynamic> json) => QuranDayLog(
        pagesRead: json['pagesRead'] as int? ?? 0,
        goalPages: json['goalPages'] as int? ?? 2,
        surahsCompleted: (json['surahsCompleted'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}

class DhikrDayLog {
  const DhikrDayLog({
    this.morningAdhkar = false,
    this.eveningAdhkar = false,
    this.customCount = 0,
  });

  final bool morningAdhkar;
  final bool eveningAdhkar;
  final int customCount;

  bool get goalMet => morningAdhkar || eveningAdhkar || customCount >= 33;

  DhikrDayLog copyWith({
    bool? morningAdhkar,
    bool? eveningAdhkar,
    int? customCount,
  }) {
    return DhikrDayLog(
      morningAdhkar: morningAdhkar ?? this.morningAdhkar,
      eveningAdhkar: eveningAdhkar ?? this.eveningAdhkar,
      customCount: customCount ?? this.customCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'morningAdhkar': morningAdhkar,
        'eveningAdhkar': eveningAdhkar,
        'customCount': customCount,
      };

  factory DhikrDayLog.fromJson(Map<String, dynamic> json) => DhikrDayLog(
        morningAdhkar: json['morningAdhkar'] as bool? ?? false,
        eveningAdhkar: json['eveningAdhkar'] as bool? ?? false,
        customCount: json['customCount'] as int? ?? 0,
      );
}

class DailyLog {
  const DailyLog({
    required this.dateKey,
    required this.date,
    this.prayers = const [],
    this.quran = const QuranDayLog(),
    this.dhikr = const DhikrDayLog(),
    this.relapseCount = 0,
    this.dailyScore = 0,
  });

  final String dateKey;
  final DateTime date;
  final List<PrayerEntry> prayers;
  final QuranDayLog quran;
  final DhikrDayLog dhikr;
  final int relapseCount;
  final int dailyScore;

  int get prayersCompleted =>
      prayers.where((p) => p.completed).length;

  DailyLog copyWith({
    List<PrayerEntry>? prayers,
    QuranDayLog? quran,
    DhikrDayLog? dhikr,
    int? relapseCount,
    int? dailyScore,
  }) {
    return DailyLog(
      dateKey: dateKey,
      date: date,
      prayers: prayers ?? this.prayers,
      quran: quran ?? this.quran,
      dhikr: dhikr ?? this.dhikr,
      relapseCount: relapseCount ?? this.relapseCount,
      dailyScore: dailyScore ?? this.dailyScore,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'date': date.toIso8601String(),
        'prayers': prayers.map((p) => p.toJson()).toList(),
        'quran': quran.toJson(),
        'dhikr': dhikr.toJson(),
        'relapseCount': relapseCount,
        'dailyScore': dailyScore,
      };

  factory DailyLog.fromJson(Map<String, dynamic> json) => DailyLog(
        dateKey: json['dateKey'] as String,
        date: DateTime.parse(json['date'] as String),
        prayers: (json['prayers'] as List<dynamic>?)
                ?.map((e) => PrayerEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            PrayerEntry.defaultEntries(),
        quran: QuranDayLog.fromJson(
          json['quran'] as Map<String, dynamic>? ?? {},
        ),
        dhikr: DhikrDayLog.fromJson(
          json['dhikr'] as Map<String, dynamic>? ?? {},
        ),
        relapseCount: json['relapseCount'] as int? ?? 0,
        dailyScore: json['dailyScore'] as int? ?? 0,
      );
}

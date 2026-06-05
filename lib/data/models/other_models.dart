import 'enums.dart';

class UserSettings {
  const UserSettings({
    this.city,
    this.latitude,
    this.longitude,
    this.calculationMethod = 'muslim_world_league',
    this.quranDailyGoalPages = 2,
    this.darkMode = true,
    this.onboardingComplete = false,
    this.notificationsEnabled = true,
  });

  final String? city;
  final double? latitude;
  final double? longitude;
  final String calculationMethod;
  final int quranDailyGoalPages;
  final bool darkMode;
  final bool onboardingComplete;
  final bool notificationsEnabled;

  UserSettings copyWith({
    String? city,
    double? latitude,
    double? longitude,
    String? calculationMethod,
    int? quranDailyGoalPages,
    bool? darkMode,
    bool? onboardingComplete,
    bool? notificationsEnabled,
  }) {
    return UserSettings(
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      quranDailyGoalPages: quranDailyGoalPages ?? this.quranDailyGoalPages,
      darkMode: darkMode ?? this.darkMode,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'calculationMethod': calculationMethod,
        'quranDailyGoalPages': quranDailyGoalPages,
        'darkMode': darkMode,
        'onboardingComplete': onboardingComplete,
        'notificationsEnabled': notificationsEnabled,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
        city: json['city'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        calculationMethod:
            json['calculationMethod'] as String? ?? 'muslim_world_league',
        quranDailyGoalPages: json['quranDailyGoalPages'] as int? ?? 2,
        darkMode: json['darkMode'] as bool? ?? true,
        onboardingComplete: json['onboardingComplete'] as bool? ?? false,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      );
}

class QadhaDebt {
  const QadhaDebt({
    required this.id,
    required this.prayer,
    required this.owedCount,
    this.reason,
    this.createdAt,
  });

  final String id;
  final PrayerName prayer;
  final int owedCount;
  final String? reason;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'prayer': prayer.name,
        'owedCount': owedCount,
        'reason': reason,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory QadhaDebt.fromJson(Map<String, dynamic> json) => QadhaDebt(
        id: json['id'] as String,
        prayer: PrayerName.values.byName(json['prayer'] as String),
        owedCount: json['owedCount'] as int,
        reason: json['reason'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}

class FastingLog {
  const FastingLog({
    required this.dateKey,
    this.fasted = false,
    this.type = FastingType.none,
    this.notes,
  });

  final String dateKey;
  final bool fasted;
  final FastingType type;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'fasted': fasted,
        'type': type.name,
        'notes': notes,
      };

  factory FastingLog.fromJson(Map<String, dynamic> json) => FastingLog(
        dateKey: json['dateKey'] as String,
        fasted: json['fasted'] as bool? ?? false,
        type: FastingType.values.byName(json['type'] as String? ?? 'none'),
        notes: json['notes'] as String?,
      );
}

class FastingQadhaProfile {
  const FastingQadhaProfile({
    this.daysOwed = 0,
    this.ramadanYear,
    this.notes,
    this.updatedAt,
  });

  final int daysOwed;
  final int? ramadanYear;
  final String? notes;
  final DateTime? updatedAt;

  int remaining(int completed) => (daysOwed - completed).clamp(0, daysOwed);

  FastingQadhaProfile copyWith({
    int? daysOwed,
    int? ramadanYear,
    String? notes,
    DateTime? updatedAt,
  }) {
    return FastingQadhaProfile(
      daysOwed: daysOwed ?? this.daysOwed,
      ramadanYear: ramadanYear ?? this.ramadanYear,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'daysOwed': daysOwed,
        'ramadanYear': ramadanYear,
        'notes': notes,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory FastingQadhaProfile.fromJson(Map<String, dynamic> json) =>
      FastingQadhaProfile(
        daysOwed: json['daysOwed'] as int? ?? 0,
        ramadanYear: json['ramadanYear'] as int?,
        notes: json['notes'] as String?,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );
}

class FastingQadhaCompletion {
  const FastingQadhaCompletion({
    required this.id,
    required this.date,
    this.notes,
  });

  final String id;
  final DateTime date;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory FastingQadhaCompletion.fromJson(Map<String, dynamic> json) =>
      FastingQadhaCompletion(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String?,
      );
}

class SadaqahLog {
  const SadaqahLog({
    required this.id,
    required this.date,
    this.amount = 0,
    this.description,
    this.isAnonymous = true,
  });

  final String id;
  final DateTime date;
  final double amount;
  final String? description;
  final bool isAnonymous;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'description': description,
        'isAnonymous': isAnonymous,
      };

  factory SadaqahLog.fromJson(Map<String, dynamic> json) => SadaqahLog(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        description: json['description'] as String?,
        isAnonymous: json['isAnonymous'] as bool? ?? true,
      );
}

class JannahGoal {
  const JannahGoal({
    required this.id,
    required this.title,
    this.description,
    this.targetValue = 100,
    this.currentValue = 0,
    this.category = GoalCategory.worship,
    this.deadline,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String? description;
  final int targetValue;
  final int currentValue;
  final GoalCategory category;
  final DateTime? deadline;
  final bool isCompleted;

  double get progress =>
      targetValue == 0 ? 0 : (currentValue / targetValue).clamp(0, 1);

  JannahGoal copyWith({
    String? title,
    String? description,
    int? targetValue,
    int? currentValue,
    GoalCategory? category,
    DateTime? deadline,
    bool? isCompleted,
  }) {
    return JannahGoal(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'targetValue': targetValue,
        'currentValue': currentValue,
        'category': category.name,
        'deadline': deadline?.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory JannahGoal.fromJson(Map<String, dynamic> json) => JannahGoal(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        targetValue: json['targetValue'] as int? ?? 100,
        currentValue: json['currentValue'] as int? ?? 0,
        category: GoalCategory.values
            .byName(json['category'] as String? ?? 'worship'),
        deadline: json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}

class Achievement {
  const Achievement({
    required this.key,
    required this.title,
    required this.description,
    required this.requiredValue,
    this.unlockedAt,
  });

  final String key;
  final String title;
  final String description;
  final int requiredValue;
  final DateTime? unlockedAt;

  bool get isUnlocked => unlockedAt != null;

  Achievement copyWith({DateTime? unlockedAt}) => Achievement(
        key: key,
        title: title,
        description: description,
        requiredValue: requiredValue,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'description': description,
        'requiredValue': requiredValue,
        'unlockedAt': unlockedAt?.toIso8601String(),
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        key: json['key'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        requiredValue: json['requiredValue'] as int,
        unlockedAt: json['unlockedAt'] != null
            ? DateTime.parse(json['unlockedAt'] as String)
            : null,
      );
}

class ConsistencyProfile {
  const ConsistencyProfile({
    this.consistencyLevel = 1,
    this.totalXp = 0,
  });

  final int consistencyLevel;
  final int totalXp;

  ConsistencyProfile copyWith({int? consistencyLevel, int? totalXp}) =>
      ConsistencyProfile(
        consistencyLevel: consistencyLevel ?? this.consistencyLevel,
        totalXp: totalXp ?? this.totalXp,
      );

  Map<String, dynamic> toJson() => {
        'consistencyLevel': consistencyLevel,
        'totalXp': totalXp,
      };

  factory ConsistencyProfile.fromJson(Map<String, dynamic> json) =>
      ConsistencyProfile(
        consistencyLevel: json['consistencyLevel'] as int? ?? 1,
        totalXp: json['totalXp'] as int? ?? 0,
      );
}

class MotivationContent {
  const MotivationContent({
    required this.verseText,
    required this.verseReference,
    required this.hadithText,
    required this.hadithReference,
    required this.quoteText,
    required this.quoteAuthor,
  });

  final String verseText;
  final String verseReference;
  final String hadithText;
  final String hadithReference;
  final String quoteText;
  final String quoteAuthor;
}

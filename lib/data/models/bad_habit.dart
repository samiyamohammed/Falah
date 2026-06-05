enum HabitDayStatus { clean, failed }

class HabitDayLog {
  const HabitDayLog({
    required this.dateKey,
    required this.status,
    this.notes,
    this.loggedAt,
  });

  final String dateKey;
  final HabitDayStatus status;
  final String? notes;
  final DateTime? loggedAt;

  bool get isClean => status == HabitDayStatus.clean;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'status': status.name,
        'notes': notes,
        'loggedAt': loggedAt?.toIso8601String(),
      };

  factory HabitDayLog.fromJson(Map<String, dynamic> json) => HabitDayLog(
        dateKey: json['dateKey'] as String,
        status: HabitDayStatus.values.byName(json['status'] as String),
        notes: json['notes'] as String?,
        loggedAt: json['loggedAt'] != null
            ? DateTime.parse(json['loggedAt'] as String)
            : null,
      );
}

class BadHabit {
  const BadHabit({
    required this.id,
    required this.name,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastRelapseAt,
    this.isActive = true,
    this.createdAt,
    this.iconKey,
  });

  final String id;
  final String name;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastRelapseAt;
  final bool isActive;
  final DateTime? createdAt;
  final String? iconKey;

  BadHabit copyWith({
    String? name,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastRelapseAt,
    bool? isActive,
    String? iconKey,
  }) {
    return BadHabit(
      id: id,
      name: name ?? this.name,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastRelapseAt: lastRelapseAt ?? this.lastRelapseAt,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastRelapseAt': lastRelapseAt?.toIso8601String(),
        'isActive': isActive,
        'createdAt': createdAt?.toIso8601String(),
        'iconKey': iconKey,
      };

  factory BadHabit.fromJson(Map<String, dynamic> json) => BadHabit(
        id: json['id'] as String,
        name: json['name'] as String,
        currentStreak: json['currentStreak'] as int? ?? 0,
        longestStreak: json['longestStreak'] as int? ?? 0,
        lastRelapseAt: json['lastRelapseAt'] != null
            ? DateTime.parse(json['lastRelapseAt'] as String)
            : null,
        isActive: json['isActive'] as bool? ?? true,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        iconKey: json['iconKey'] as String?,
      );
}

class HabitRelapse {
  const HabitRelapse({
    required this.id,
    required this.habitId,
    required this.occurredAt,
    this.triggerNotes,
    this.supportiveReminder,
  });

  final String id;
  final String habitId;
  final DateTime occurredAt;
  final String? triggerNotes;
  final String? supportiveReminder;

  Map<String, dynamic> toJson() => {
        'id': id,
        'habitId': habitId,
        'occurredAt': occurredAt.toIso8601String(),
        'triggerNotes': triggerNotes,
        'supportiveReminder': supportiveReminder,
      };

  factory HabitRelapse.fromJson(Map<String, dynamic> json) => HabitRelapse(
        id: json['id'] as String,
        habitId: json['habitId'] as String,
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        triggerNotes: json['triggerNotes'] as String?,
        supportiveReminder: json['supportiveReminder'] as String?,
      );
}

class HabitSummary {
  const HabitSummary({
    required this.habit,
    required this.recentDays,
    required this.monthCleanRate,
    required this.monthCleanCount,
    required this.monthFailedCount,
    required this.encouragement,
  });

  final BadHabit habit;
  final List<HabitDayLog?> recentDays;
  final double monthCleanRate;
  final int monthCleanCount;
  final int monthFailedCount;
  final String encouragement;
}

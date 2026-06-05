import 'enums.dart';

class PrayerEntry {
  const PrayerEntry({
    required this.name,
    this.completed = false,
    this.onTime = false,
    this.inCongregation = false,
    this.scheduledAt,
    this.completedAt,
  });

  final PrayerName name;
  final bool completed;
  final bool onTime;
  final bool inCongregation;
  final DateTime? scheduledAt;
  final DateTime? completedAt;

  PrayerEntry copyWith({
    bool? completed,
    bool? onTime,
    bool? inCongregation,
    DateTime? scheduledAt,
    DateTime? completedAt,
  }) {
    return PrayerEntry(
      name: name,
      completed: completed ?? this.completed,
      onTime: onTime ?? this.onTime,
      inCongregation: inCongregation ?? this.inCongregation,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name.name,
        'completed': completed,
        'onTime': onTime,
        'inCongregation': inCongregation,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory PrayerEntry.fromJson(Map<String, dynamic> json) {
    return PrayerEntry(
      name: PrayerName.values.byName(json['name'] as String),
      completed: json['completed'] as bool? ?? false,
      onTime: json['onTime'] as bool? ?? false,
      inCongregation: json['inCongregation'] as bool? ?? false,
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.parse(json['scheduledAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  static List<PrayerEntry> defaultEntries() =>
      PrayerName.values.map((n) => PrayerEntry(name: n)).toList();
}

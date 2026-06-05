class PeriodSettings {
  const PeriodSettings({
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
  });

  final int averageCycleLength;
  final int averagePeriodLength;

  PeriodSettings copyWith({
    int? averageCycleLength,
    int? averagePeriodLength,
  }) {
    return PeriodSettings(
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
    );
  }

  Map<String, dynamic> toJson() => {
        'averageCycleLength': averageCycleLength,
        'averagePeriodLength': averagePeriodLength,
      };

  factory PeriodSettings.fromJson(Map<String, dynamic> json) => PeriodSettings(
        averageCycleLength: json['averageCycleLength'] as int? ?? 28,
        averagePeriodLength: json['averagePeriodLength'] as int? ?? 5,
      );
}

class PeriodCycle {
  const PeriodCycle({
    required this.id,
    required this.startDate,
    this.endDate,
    this.notes,
  });

  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;

  int get lengthInDays {
    final end = endDate ?? DateTime.now();
    return end.difference(startDate).inDays + 1;
  }

  bool contains(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (day.isBefore(start)) return false;
    if (endDate == null) return true;
    final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
    return !day.isAfter(end);
  }

  PeriodCycle copyWith({DateTime? endDate, String? notes}) => PeriodCycle(
        id: id,
        startDate: startDate,
        endDate: endDate ?? this.endDate,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'notes': notes,
      };

  factory PeriodCycle.fromJson(Map<String, dynamic> json) => PeriodCycle(
        id: json['id'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        notes: json['notes'] as String?,
      );
}

class PeriodStatus {
  const PeriodStatus({
    required this.isOnPeriod,
    this.activeCycle,
    this.currentDay,
    this.predictedNextStart,
    this.daysUntilNext,
    this.settings = const PeriodSettings(),
  });

  final bool isOnPeriod;
  final PeriodCycle? activeCycle;
  final int? currentDay;
  final DateTime? predictedNextStart;
  final int? daysUntilNext;
  final PeriodSettings settings;

  static const inactive = PeriodStatus(isOnPeriod: false);
}

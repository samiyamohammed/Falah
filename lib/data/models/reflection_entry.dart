class ReflectionEntry {
  const ReflectionEntry({
    required this.dateKey,
    this.allPrayersDone = false,
    this.quranRead = false,
    this.bestDeed,
    this.improveTomorrow,
    this.createdAt,
  });

  final String dateKey;
  final bool allPrayersDone;
  final bool quranRead;
  final String? bestDeed;
  final String? improveTomorrow;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'allPrayersDone': allPrayersDone,
        'quranRead': quranRead,
        'bestDeed': bestDeed,
        'improveTomorrow': improveTomorrow,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory ReflectionEntry.fromJson(Map<String, dynamic> json) => ReflectionEntry(
        dateKey: json['dateKey'] as String,
        allPrayersDone: json['allPrayersDone'] as bool? ?? false,
        quranRead: json['quranRead'] as bool? ?? false,
        bestDeed: json['bestDeed'] as String?,
        improveTomorrow: json['improveTomorrow'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}

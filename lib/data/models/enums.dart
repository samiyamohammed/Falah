enum PrayerName { fajr, dhuhr, asr, maghrib, isha }

enum FastingType { none, ramadan, qadha, monday, thursday, voluntary }

enum GoalCategory { quran, charity, character, worship, other }

extension PrayerNameX on PrayerName {
  String get label {
    switch (this) {
      case PrayerName.fajr:
        return 'Fajr';
      case PrayerName.dhuhr:
        return 'Dhuhr';
      case PrayerName.asr:
        return 'Asr';
      case PrayerName.maghrib:
        return 'Maghrib';
      case PrayerName.isha:
        return 'Isha';
    }
  }

  String get key => name;
}

extension FastingTypeX on FastingType {
  String get label {
    switch (this) {
      case FastingType.none:
        return 'Not fasting';
      case FastingType.ramadan:
        return 'Ramadan';
      case FastingType.qadha:
        return 'Ramadan Qadha';
      case FastingType.monday:
        return 'Monday';
      case FastingType.thursday:
        return 'Thursday';
      case FastingType.voluntary:
        return 'Voluntary';
    }
  }
}

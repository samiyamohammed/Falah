import 'package:adhan/adhan.dart';

class PrayerTimeHelper {
  static PrayerTimes compute({
    required double latitude,
    required double longitude,
    required DateTime date,
    CalculationMethod method = CalculationMethod.muslim_world_league,
    Madhab madhab = Madhab.shafi,
  }) {
    final coords = Coordinates(latitude, longitude);
    final params = method.getParameters();
    params.madhab = madhab;
    return PrayerTimes(
      coords,
      DateComponents.from(date),
      params,
    );
  }

  static Map<String, DateTime> toMap(PrayerTimes times) {
    return {
      'fajr': times.fajr,
      'dhuhr': times.dhuhr,
      'asr': times.asr,
      'maghrib': times.maghrib,
      'isha': times.isha,
    };
  }

  static String formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

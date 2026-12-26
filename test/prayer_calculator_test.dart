import 'package:flutter_test/flutter_test.dart';
import 'package:simple_adhan/models/prayer_models.dart';
import 'package:simple_adhan/services/prayer_calculator.dart';

void main() {
  group('PrayerCalculator offline tests', () {
    test('calculates Cairo prayer times for 2026-12-26 accurately', () {
      final times = PrayerCalculator.calculateForDate(
        date: DateTime(2026, 12, 26),
        latitude: 30.0444,
        longitude: 31.2357,
        timezoneOffsetHours: 2.0,
        method: CalculationMethod.egyptian,
      );

      int mins(DateTime dt) => dt.hour * 60 + dt.minute;

      expect(mins(times.fajr), inInclusiveRange(5 * 60 + 10, 5 * 60 + 22));
      expect(mins(times.dhuhr), inInclusiveRange(11 * 60 + 50, 12 * 60 + 5));
      expect(mins(times.asr), inInclusiveRange(14 * 60 + 35, 15 * 60 + 25));
      expect(mins(times.maghrib), inInclusiveRange(16 * 60 + 55, 17 * 60 + 10));
      expect(mins(times.isha), inInclusiveRange(18 * 60 + 15, 18 * 60 + 35));
    });

    test('calculates Hijri date offline for 2026-12-26', () {
      final hijri = PrayerCalculator.gregorianToHijri(DateTime(2026, 12, 26));
      expect(hijri.year, 1448);
      expect(hijri.month, 7); // Rajab
      expect(hijri.day, inInclusiveRange(15, 17));
    });

    test('orders all 5 prayers chronologically', () {
      final times = PrayerCalculator.calculateForDate(
        date: DateTime(2026, 6, 15),
        latitude: 21.3891,
        longitude: 39.8579,
        timezoneOffsetHours: 3.0,
        method: CalculationMethod.ummAlQura,
      );

      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);
    });
  });
}

import 'dart:math' as math;

import '../models/prayer_models.dart';

class PrayerCalculator {
  const PrayerCalculator._();

  static PrayerDayTimes calculateForDate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    CalculationMethod method = CalculationMethod.egyptian,
    AsrMadhab madhab = AsrMadhab.shafii,
  }) {
    final localDay = DateTime(date.year, date.month, date.day);
    final jd = _julianDay(localDay.year, localDay.month, localDay.day) -
        longitude / 360.0;

    final params = _methodParams(method);

    // Initial estimates (hours)
    double fajrT = 5.0;
    double sunriseT = 6.0;
    double dhuhrT = 12.0;
    double asrT = 15.0;
    double sunsetT = 18.0;
    double ishaT = 19.0;

    // 2 iterations for high solar accuracy
    for (int i = 0; i < 2; i++) {
      fajrT = _sunAngleTime(
        jd + fajrT / 24.0,
        latitude,
        params.fajrAngle,
        ccw: true,
      );
      sunriseT = _sunAngleTime(
        jd + sunriseT / 24.0,
        latitude,
        0.8333,
        ccw: true,
      );
      dhuhrT = _midDay(jd + dhuhrT / 24.0);
      asrT = _asrTime(
        jd + asrT / 24.0,
        latitude,
        madhab == AsrMadhab.hanafi ? 2.0 : 1.0,
      );
      sunsetT = _sunAngleTime(
        jd + sunsetT / 24.0,
        latitude,
        0.8333,
        ccw: false,
      );
      if (params.ishaMinutes != null) {
        ishaT = sunsetT + params.ishaMinutes! / 60.0;
      } else {
        ishaT = _sunAngleTime(
          jd + ishaT / 24.0,
          latitude,
          params.ishaAngle,
          ccw: false,
        );
      }
    }

    final offset = timezoneOffsetHours - longitude / 15.0;

    DateTime toLocalDateTime(double hours) {
      final adjusted = hours + offset;
      final totalMinutes = (adjusted * 60).round();
      return DateTime(
        localDay.year,
        localDay.month,
        localDay.day,
      ).add(Duration(minutes: totalMinutes));
    }

    return PrayerDayTimes(
      date: localDay,
      hijriDate: gregorianToHijri(localDay),
      fajr: toLocalDateTime(fajrT),
      sunrise: toLocalDateTime(sunriseT),
      dhuhr: toLocalDateTime(dhuhrT),
      asr: toLocalDateTime(asrT),
      maghrib: toLocalDateTime(sunsetT),
      isha: toLocalDateTime(ishaT),
    );
  }

  static double _julianDay(int year, int month, int day) {
    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double decl, double eqTime}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * _dSin(g) + 0.020 * _dSin(2 * g),
    );

    final e = 23.439 - 0.00000036 * d;
    final ra = _dAtan2(_dCos(e) * _dSin(l), _dCos(l)) / 15.0;
    final eqTime = q / 15.0 - _fixHour(ra);
    final decl = _dAsin(_dSin(e) * _dSin(l));
    return (decl: decl, eqTime: eqTime);
  }

  static double _midDay(double jd) {
    final eqTime = _sunPosition(jd).eqTime;
    return _fixHour(12.0 - eqTime);
  }

  static double _sunAngleTime(
    double jd,
    double latitude,
    double angle, {
    required bool ccw,
  }) {
    final decl = _sunPosition(jd).decl;
    final noon = _midDay(jd);
    final num = -_dSin(angle) - _dSin(decl) * _dSin(latitude);
    final den = _dCos(decl) * _dCos(latitude);
    final ratio = (num / den).clamp(-1.0, 1.0);
    final t = _dAcos(ratio) / 15.0;
    return noon + (ccw ? -t : t);
  }

  static double _asrTime(double jd, double latitude, double shadowFactor) {
    final decl = _sunPosition(jd).decl;
    final angle = -_dAcot(shadowFactor + _dTan((latitude - decl).abs()));
    return _sunAngleTime(jd, latitude, angle, ccw: false);
  }

  static _MethodParameters _methodParams(CalculationMethod method) {
    switch (method) {
      case CalculationMethod.egyptian:
        return const _MethodParameters(fajrAngle: 19.5, ishaAngle: 17.5);
      case CalculationMethod.ummAlQura:
        return const _MethodParameters(
          fajrAngle: 18.5,
          ishaAngle: 0,
          ishaMinutes: 90,
        );
      case CalculationMethod.muslimWorldLeague:
        return const _MethodParameters(fajrAngle: 18.0, ishaAngle: 17.0);
      case CalculationMethod.isna:
        return const _MethodParameters(fajrAngle: 15.0, ishaAngle: 15.0);
      case CalculationMethod.karachi:
        return const _MethodParameters(fajrAngle: 18.0, ishaAngle: 18.0);
    }
  }

  /// Offline Kuwaiti / Astronomical Tabular Hijri conversion.
  static HijriDate gregorianToHijri(DateTime date) {
    final day = date.day;
    final month = date.month;
    final year = date.year;

    int m = month;
    int y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    int a = (y / 100).floor();
    int b = 2 - a + (a / 4).floor();
    if (y < 1583) b = 0;
    if (y == 1582) {
      if (m > 10) b = -10;
      if (m == 10) {
        b = 0;
        if (day > 4) b = -10;
      }
    }

    final jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;

    int b2 = 0;
    if (jd > 2299160) {
      final a2 = ((jd - 1867216.25) / 36524.25).floor();
      b2 = 1 + a2 - (a2 / 4).floor();
    }
    final bb = jd + b2 + 1524;
    int cc = ((bb - 122.1) / 365.25).floor();
    final dd = (365.25 * cc).floor();
    int ee = ((bb - dd) / 30.6001).floor();
    final gDay = (bb - dd) - (30.6001 * ee).floor();
    int gMonth = ee - 1;
    if (ee > 13) {
      cc += 1;
      gMonth = ee - 13;
    }
    final gYear = cc - 4716;

    // Kuwaiti algorithm adjustment
    final iyear = 10631.0 / 30.0;
    const epochAstro = 1948084.0;
    const shift1 = 8.01 / 60.0;

    final jdCalc = _julianDay(gYear, gMonth, gDay).floor() + 1;
    double z = jdCalc - epochAstro;
    final cyc = (z / 10631.0).floor();
    z = z - 10631 * cyc;
    final j = ((z - shift1) / iyear).floor();
    final iy = 30 * cyc + j;
    z = z - (j * iyear + shift1).floor();
    int im = ((z + 28.5001) / 29.5).floor();
    if (im == 13) im = 12;
    final id = z.floor() - (29.5001 * im - 29).floor();

    return HijriDate(year: iy, month: im, day: id);
  }

  static double _dSin(double d) => math.sin(d * math.pi / 180.0);
  static double _dCos(double d) => math.cos(d * math.pi / 180.0);
  static double _dTan(double d) => math.tan(d * math.pi / 180.0);
  static double _dAsin(double x) => math.asin(x) * 180.0 / math.pi;
  static double _dAcos(double x) => math.acos(x) * 180.0 / math.pi;
  static double _dAtan2(double y, double x) =>
      math.atan2(y, x) * 180.0 / math.pi;
  static double _dAcot(double x) => math.atan(1.0 / x) * 180.0 / math.pi;

  static double _fixAngle(double a) => a - 360.0 * (a / 360.0).floor();
  static double _fixHour(double a) => a - 24.0 * (a / 24.0).floor();
}

class _MethodParameters {
  const _MethodParameters({
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaMinutes,
  });

  final double fajrAngle;
  final double ishaAngle;
  final int? ishaMinutes;
}

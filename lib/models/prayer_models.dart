enum PrayerType {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

enum CalculationMethod {
  egyptian,
  ummAlQura,
  muslimWorldLeague,
  isna,
  karachi,
}

enum AsrMadhab {
  shafii,
  hanafi,
}

class PrayerSunnahInfo {
  const PrayerSunnahInfo({
    required this.fardRakaat,
    required this.sunnahBefore,
    required this.sunnahAfter,
    required this.isSunnahMuakkadah,
    required this.imageAsset,
  });

  final int fardRakaat;
  final int sunnahBefore;
  final int sunnahAfter;
  final bool isSunnahMuakkadah;
  final String imageAsset;

  int get totalSunnah => sunnahBefore + sunnahAfter;
}

const Map<PrayerType, PrayerSunnahInfo> prayerMetadata = {
  PrayerType.fajr: PrayerSunnahInfo(
    fardRakaat: 2,
    sunnahBefore: 2,
    sunnahAfter: 0,
    isSunnahMuakkadah: true,
    imageAsset: 'assets/images/fajr.jpeg',
  ),
  PrayerType.dhuhr: PrayerSunnahInfo(
    fardRakaat: 4,
    sunnahBefore: 4,
    sunnahAfter: 2,
    isSunnahMuakkadah: true,
    imageAsset: 'assets/images/dhuhr.jpeg',
  ),
  PrayerType.asr: PrayerSunnahInfo(
    fardRakaat: 4,
    sunnahBefore: 4,
    sunnahAfter: 0,
    isSunnahMuakkadah: false,
    imageAsset: 'assets/images/asr.jpeg',
  ),
  PrayerType.maghrib: PrayerSunnahInfo(
    fardRakaat: 3,
    sunnahBefore: 0,
    sunnahAfter: 2,
    isSunnahMuakkadah: true,
    imageAsset: 'assets/images/maghrib.jpeg',
  ),
  PrayerType.isha: PrayerSunnahInfo(
    fardRakaat: 4,
    sunnahBefore: 0,
    sunnahAfter: 2,
    isSunnahMuakkadah: true,
    imageAsset: 'assets/images/isha.jpeg',
  ),
};

class CityLocation {
  const CityLocation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.countryAr,
    required this.countryEn,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffsetHours,
    required this.defaultMethod,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String countryAr;
  final String countryEn;
  final double latitude;
  final double longitude;
  final double timezoneOffsetHours;
  final CalculationMethod defaultMethod;

  String displayName(bool isArabic) {
    if (isArabic) {
      return countryAr.isEmpty ? nameAr : '$nameAr، $countryAr';
    }
    return countryEn.isEmpty ? nameEn : '$nameEn, $countryEn';
  }
}

class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  final int year;
  final int month;
  final int day;
}

class PrayerDayTimes {
  const PrayerDayTimes({
    required this.date,
    required this.hijriDate,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final HijriDate hijriDate;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime timeFor(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return fajr;
      case PrayerType.dhuhr:
        return dhuhr;
      case PrayerType.asr:
        return asr;
      case PrayerType.maghrib:
        return maghrib;
      case PrayerType.isha:
        return isha;
    }
  }
}

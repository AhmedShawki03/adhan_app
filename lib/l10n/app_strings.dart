import '../models/prayer_models.dart';

class AppStrings {
  AppStrings(this.isArabic);
  final bool isArabic;

  String get appTitle => isArabic ? 'الأذان البسيط' : 'Simple Adhan';
  String get nextPrayer => isArabic ? 'الصلاة القادمة' : 'Next Prayer';
  String get remainingForAdhan =>
      isArabic ? 'متبقي على الأذان' : 'Remaining until Adhan';
  String get todaysPrayers => isArabic ? 'مواقيت اليوم' : "Today's Prayers";
  String get toggleAdhanHint =>
      isArabic ? 'تشغيل / كتم الأذان' : 'Enable / Mute Adhan';
  String get nextBadge => isArabic ? 'التالية' : 'Next';

  String get settingsTitle =>
      isArabic ? 'الإعدادات والأذان' : 'Adhan & Settings';
  String get deviceAdhanSounds =>
      isArabic ? 'أصوات الأذان من الجهاز' : 'Adhan Sounds from Device';
  String get deviceAdhanSubtitle => isArabic
      ? 'اختر ملفاً لصلاة الفجر وملفاً مختلفاً لباقي الصلوات.'
      : 'Choose one audio file for Fajr and another for the other prayers.';
  String get fajrAdhan => isArabic ? 'أذان صلاة الفجر' : 'Fajr Adhan';
  String get otherPrayersAdhan =>
      isArabic ? 'أذان باقي الصلوات' : 'Other Prayers Adhan';
  String get chooseFromMobile =>
      isArabic ? 'اختر من الموبايل' : 'Choose from Device';
  String get preview => isArabic ? 'تجربة' : 'Test';
  String get stopPreview => isArabic ? 'إيقاف' : 'Stop';
  String get preferences => isArabic ? 'التفضيلات' : 'Preferences';
  String get appLanguage => isArabic ? 'لغة التطبيق' : 'App Language';
  String get cityLocalCalc =>
      isArabic ? 'المدينة (حساب محلي)' : 'City (Local Calc)';
  String get calculatedOffline => isArabic
      ? 'تُحسب المواقيت بدون إنترنت'
      : 'Calculated completely offline';
  String get format24Hour => isArabic ? 'نظام ٢٤ ساعة' : '24-Hour Format';
  String get alertInSilentMode =>
      isArabic ? 'التنبيه في الوضع الصامت' : 'Alert in Silent Mode';
  String get alertInSilentSubtitle => isArabic
      ? 'تشغيل الأذان حتى لو كان الهاتف صامتاً'
      : 'Play Adhan even if phone is on silent';
  String get adhanFolderNote => isArabic
      ? 'مجلد الأصوات: أصوات الاذان'
      : 'Audio folder: أصوات الاذان';
  String get testAlertScreen =>
      isArabic ? 'معاينة شاشة التنبيه' : 'Preview Alert Screen';

  // Alert screen
  String prayerNowTitle(PrayerType prayer) {
    if (isArabic) {
      return 'حان الآن موعد ${prayerWithPrefix(prayer)}';
    }
    return 'It is now time for ${prayerName(prayer)} Prayer';
  }

  String fardBadge(PrayerType prayer) {
    final fard = prayerMetadata[prayer]!.fardRakaat;
    if (isArabic) {
      return '${prayerWithPrefix(prayer)} • ${toArabicDigits(fard.toString())} ركعات فرض';
    }
    return '${prayerName(prayer)} • $fard Fard Rakaat';
  }

  String sunnahSectionTitle(PrayerType prayer) {
    final info = prayerMetadata[prayer]!;
    if (isArabic) {
      return info.isSunnahMuakkadah
          ? 'السنن المؤكدة ل${prayerWithPrefix(prayer)}'
          : 'السنن المستحبة ل${prayerWithPrefix(prayer)}';
    }
    return info.isSunnahMuakkadah
        ? 'Confirmed Sunnah for ${prayerName(prayer)}'
        : 'Recommended Sunnah for ${prayerName(prayer)}';
  }

  String rakaatCountLabel(int count) {
    if (isArabic) {
      return '${toArabicDigits(count.toString())} ركعات';
    }
    return '$count Rakaat';
  }

  String sunnahBeforeLabel(int count) {
    if (isArabic) {
      if (count == 2) return '٢ ركعتان قبل الفرض';
      return '${toArabicDigits(count.toString())} ركعات قبل الفرض';
    }
    return '$count Rakaat before Fard';
  }

  String sunnahAfterLabel(int count) {
    if (isArabic) {
      if (count == 2) return '٢ ركعتان بعد الفرض';
      return '${toArabicDigits(count.toString())} ركعات بعد الفرض';
    }
    return '$count Rakaat after Fard';
  }

  String get asrSunnahNote => isArabic
      ? '٤ ركعات قبل الفرض (غير مؤكدة)'
      : '4 Rakaat before Fard (Ghayr Muakkadah)';

  String get close => isArabic ? 'إغلاق' : 'Close';
  String get upcomingPrefix => isArabic ? 'القادمة:' : 'Next:';
  String get remainingShort => isArabic ? 'متبقي' : 'in';

  // Location & Audio pickers
  String get selectLocation => isArabic ? 'تحديد الموقع' : 'Select Location';
  String get searchCity =>
      isArabic ? 'ابحث عن مدينة...' : 'Search city...';
  String get useGps =>
      isArabic ? 'تحديد الموقع عبر GPS' : 'Use GPS Location';
  String get manualCoords =>
      isArabic ? 'إدخال الإحداثيات يدوياً' : 'Enter Coordinates Manually';
  String get latitude => isArabic ? 'خط العرض (Latitude)' : 'Latitude';
  String get longitude => isArabic ? 'خط الطول (Longitude)' : 'Longitude';
  String get timezoneOffset =>
      isArabic ? 'فرق التوقيت (UTC)' : 'Timezone Offset (UTC)';
  String get calcMethod =>
      isArabic ? 'طريقة الحساب' : 'Calculation Method';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get pickFromFolder =>
      isArabic ? 'اختر من مجلد أصوات الاذان' : 'Pick from أصوات الاذان Folder';
  String get importFromDevice =>
      isArabic ? 'استيراد ملف صوتي من الجهاز' : 'Import Audio from Device';
  String get defaultLabel => isArabic ? 'قياسي' : 'Default';

  String methodName(CalculationMethod method) {
    if (isArabic) {
      switch (method) {
        case CalculationMethod.egyptian:
          return 'الهيئة المصرية العامة للمساحة';
        case CalculationMethod.ummAlQura:
          return 'أم القرى (مكة المكرمة)';
        case CalculationMethod.muslimWorldLeague:
          return 'رابطة العالم الإسلامي';
        case CalculationMethod.isna:
          return 'أمريكا الشمالية (ISNA)';
        case CalculationMethod.karachi:
          return 'جامعة العلوم الإسلامية بكراتشي';
      }
    }
    switch (method) {
      case CalculationMethod.egyptian:
        return 'Egyptian General Authority';
      case CalculationMethod.ummAlQura:
        return 'Umm Al-Qura (Makkah)';
      case CalculationMethod.muslimWorldLeague:
        return 'Muslim World League';
      case CalculationMethod.isna:
        return 'ISNA (North America)';
      case CalculationMethod.karachi:
        return 'University of Karachi';
    }
  }

  String prayerName(PrayerType prayer) {
    if (isArabic) {
      switch (prayer) {
        case PrayerType.fajr:
          return 'الفجر';
        case PrayerType.dhuhr:
          return 'الظهر';
        case PrayerType.asr:
          return 'العصر';
        case PrayerType.maghrib:
          return 'المغرب';
        case PrayerType.isha:
          return 'العشاء';
      }
    }
    switch (prayer) {
      case PrayerType.fajr:
        return 'Fajr';
      case PrayerType.dhuhr:
        return 'Dhuhr';
      case PrayerType.asr:
        return 'Asr';
      case PrayerType.maghrib:
        return 'Maghrib';
      case PrayerType.isha:
        return 'Isha';
    }
  }

  String prayerWithPrefix(PrayerType prayer) {
    if (isArabic) {
      return 'صلاة ${prayerName(prayer)}';
    }
    return '${prayerName(prayer)} Prayer';
  }

  String formatTime(DateTime dt, {required bool use24Hour}) {
    if (use24Hour) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    int h = dt.hour % 12;
    if (h == 0) h = 12;
    final hStr = h.toString().padLeft(2, '0');
    final mStr = dt.minute.toString().padLeft(2, '0');
    return '$hStr:$mStr $period';
  }

  String formatCountdown(Duration d) {
    final total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String formatHijriDate(HijriDate hijri) {
    const arMonths = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الآخر',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    const enMonths = [
      'Muharram',
      'Safar',
      'Rabi al-Awwal',
      'Rabi al-Thani',
      'Jumada al-Ula',
      'Jumada al-Akhirah',
      'Rajab',
      'Shaban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qadah',
      'Dhu al-Hijjah',
    ];
    final mIdx = (hijri.month - 1).clamp(0, 11);
    if (isArabic) {
      return '${toArabicDigits(hijri.day.toString())} ${arMonths[mIdx]} ${toArabicDigits(hijri.year.toString())} هـ';
    }
    return '${hijri.day} ${enMonths[mIdx]} ${hijri.year} AH';
  }

  String formatGregorianDate(DateTime date) {
    const arWeekdays = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const enWeekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final wd = arWeekdays[(date.weekday - 1).clamp(0, 6)];
    final mo = arMonths[(date.month - 1).clamp(0, 11)];
    if (isArabic) {
      return '$wd، ${toArabicDigits(date.day.toString())} $mo ${toArabicDigits(date.year.toString())}';
    }
    return '${enWeekdays[(date.weekday - 1).clamp(0, 6)]}, ${date.day} ${enMonths[(date.month - 1).clamp(0, 11)]} ${date.year}';
  }

  static String toArabicDigits(String input) {
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = input;
    for (int i = 0; i < western.length; i++) {
      result = result.replaceAll(western[i], eastern[i]);
    }
    return result;
  }
}

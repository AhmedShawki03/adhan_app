import 'package:shared_preferences/shared_preferences.dart';

import '../data/offline_cities.dart';
import '../models/prayer_models.dart';

class AppSettings {
  const AppSettings({
    required this.isArabic,
    required this.use24Hour,
    required this.playInSilentMode,
    required this.cityId,
    required this.customCityNameAr,
    required this.customCityNameEn,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffsetHours,
    required this.calculationMethod,
    required this.asrMadhab,
    required this.fajrAudioPath,
    required this.generalAudioPath,
    required this.enabledPrayers,
  });

  final bool isArabic;
  final bool use24Hour;
  final bool playInSilentMode;
  final String? cityId;
  final String customCityNameAr;
  final String customCityNameEn;
  final double latitude;
  final double longitude;
  final double timezoneOffsetHours;
  final CalculationMethod calculationMethod;
  final AsrMadhab asrMadhab;
  final String fajrAudioPath;
  final String generalAudioPath;
  final Map<PrayerType, bool> enabledPrayers;

  String locationTitle(bool arabic) {
    if (cityId != null) {
      final match = offlineCities.where((c) => c.id == cityId);
      if (match.isNotEmpty) {
        return match.first.displayName(arabic);
      }
    }
    return arabic ? customCityNameAr : customCityNameEn;
  }

  String cityShortName(bool arabic) {
    if (cityId != null) {
      final match = offlineCities.where((c) => c.id == cityId);
      if (match.isNotEmpty) {
        return arabic ? match.first.nameAr : match.first.nameEn;
      }
    }
    return arabic ? customCityNameAr : customCityNameEn;
  }

  AppSettings copyWith({
    bool? isArabic,
    bool? use24Hour,
    bool? playInSilentMode,
    String? cityId,
    bool clearCityId = false,
    String? customCityNameAr,
    String? customCityNameEn,
    double? latitude,
    double? longitude,
    double? timezoneOffsetHours,
    CalculationMethod? calculationMethod,
    AsrMadhab? asrMadhab,
    String? fajrAudioPath,
    String? generalAudioPath,
    Map<PrayerType, bool>? enabledPrayers,
  }) {
    return AppSettings(
      isArabic: isArabic ?? this.isArabic,
      use24Hour: use24Hour ?? this.use24Hour,
      playInSilentMode: playInSilentMode ?? this.playInSilentMode,
      cityId: clearCityId ? null : (cityId ?? this.cityId),
      customCityNameAr: customCityNameAr ?? this.customCityNameAr,
      customCityNameEn: customCityNameEn ?? this.customCityNameEn,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezoneOffsetHours: timezoneOffsetHours ?? this.timezoneOffsetHours,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      asrMadhab: asrMadhab ?? this.asrMadhab,
      fajrAudioPath: fajrAudioPath ?? this.fajrAudioPath,
      generalAudioPath: generalAudioPath ?? this.generalAudioPath,
      enabledPrayers: enabledPrayers ?? this.enabledPrayers,
    );
  }
}

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const _kIsArabic = 'is_arabic';
  static const _kUse24Hour = 'use_24_hour';
  static const _kPlayInSilentMode = 'play_in_silent_mode';
  static const _kCityId = 'city_id';
  static const _kCustomCityAr = 'custom_city_ar';
  static const _kCustomCityEn = 'custom_city_en';
  static const _kLat = 'latitude';
  static const _kLon = 'longitude';
  static const _kTz = 'timezone_offset';
  static const _kMethod = 'calc_method';
  static const _kMadhab = 'asr_madhab';
  static const _kFajrAudio = 'fajr_audio_path';
  static const _kGeneralAudio = 'general_audio_path';

  Future<AppSettings> load({
    required String defaultFajrPath,
    required String defaultGeneralPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cairo = offlineCities.first;

    final enabled = <PrayerType, bool>{};
    for (final p in PrayerType.values) {
      enabled[p] = prefs.getBool('prayer_enabled_${p.name}') ?? true;
    }

    final methodIndex = prefs.getInt(_kMethod) ?? cairo.defaultMethod.index;
    final madhabIndex = prefs.getInt(_kMadhab) ?? AsrMadhab.shafii.index;

    return AppSettings(
      isArabic: prefs.getBool(_kIsArabic) ?? true,
      use24Hour: prefs.getBool(_kUse24Hour) ?? false,
      playInSilentMode: prefs.getBool(_kPlayInSilentMode) ?? true,
      cityId: prefs.containsKey(_kCityId)
          ? prefs.getString(_kCityId)
          : cairo.id,
      customCityNameAr: prefs.getString(_kCustomCityAr) ?? 'موقع مخصص',
      customCityNameEn: prefs.getString(_kCustomCityEn) ?? 'Custom Location',
      latitude: prefs.getDouble(_kLat) ?? cairo.latitude,
      longitude: prefs.getDouble(_kLon) ?? cairo.longitude,
      timezoneOffsetHours:
          prefs.getDouble(_kTz) ?? cairo.timezoneOffsetHours,
      calculationMethod: CalculationMethod
          .values[methodIndex.clamp(0, CalculationMethod.values.length - 1)],
      asrMadhab: AsrMadhab.values[madhabIndex.clamp(0, AsrMadhab.values.length - 1)],
      fajrAudioPath: prefs.getString(_kFajrAudio) ?? defaultFajrPath,
      generalAudioPath: prefs.getString(_kGeneralAudio) ?? defaultGeneralPath,
      enabledPrayers: enabled,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsArabic, settings.isArabic);
    await prefs.setBool(_kUse24Hour, settings.use24Hour);
    await prefs.setBool(_kPlayInSilentMode, settings.playInSilentMode);
    if (settings.cityId != null) {
      await prefs.setString(_kCityId, settings.cityId!);
    } else {
      await prefs.remove(_kCityId);
    }
    await prefs.setString(_kCustomCityAr, settings.customCityNameAr);
    await prefs.setString(_kCustomCityEn, settings.customCityNameEn);
    await prefs.setDouble(_kLat, settings.latitude);
    await prefs.setDouble(_kLon, settings.longitude);
    await prefs.setDouble(_kTz, settings.timezoneOffsetHours);
    await prefs.setInt(_kMethod, settings.calculationMethod.index);
    await prefs.setInt(_kMadhab, settings.asrMadhab.index);
    await prefs.setString(_kFajrAudio, settings.fajrAudioPath);
    await prefs.setString(_kGeneralAudio, settings.generalAudioPath);
    for (final entry in settings.enabledPrayers.entries) {
      await prefs.setBool('prayer_enabled_${entry.key.name}', entry.value);
    }
  }
}

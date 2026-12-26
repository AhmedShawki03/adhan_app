import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/app_strings.dart';
import '../models/prayer_models.dart';
import '../services/adhan_audio_service.dart';
import '../services/alarm_scheduler_service.dart';
import '../services/prayer_calculator.dart';
import '../services/settings_service.dart';

class AppController extends ChangeNotifier {
  AppController({this.onOpenAlertScreen});

  final void Function(PrayerType prayer)? onOpenAlertScreen;

  AppSettings? _settings;
  PrayerDayTimes? _todayTimes;
  PrayerDayTimes? _tomorrowTimes;
  DateTime _now = DateTime.now();
  Timer? _ticker;
  bool _initialized = false;
  String? _adhanFolderPath;
  AdhanAudioFile? _fajrAudioInfo;
  AdhanAudioFile? _generalAudioInfo;

  bool get isInitialized => _initialized;
  AppSettings get settings => _settings!;
  PrayerDayTimes get todayTimes => _todayTimes!;
  DateTime get now => _now;
  String? get adhanFolderPath => _adhanFolderPath;
  AdhanAudioFile? get fajrAudioInfo => _fajrAudioInfo;
  AdhanAudioFile? get generalAudioInfo => _generalAudioInfo;
  AppStrings get strings => AppStrings(_settings?.isArabic ?? true);

  Future<void> initialize() async {
    final defaults =
        await AdhanAudioService.instance.ensureDefaultsExtracted();
    final dir = await AdhanAudioService.instance.getAdhanDirectory();
    _adhanFolderPath = dir.path;

    _settings = await SettingsService.instance.load(
      defaultFajrPath: defaults.fajrPath,
      defaultGeneralPath: defaults.generalPath,
    );

    await _refreshAudioInfo();
    _recalculateForCurrentDate();

    await AlarmSchedulerService.instance.requestPermissions();
    await AlarmSchedulerService.instance.scheduleUpcomingPrayers(_settings!);

    AlarmSchedulerService.instance.initialize(
      onPrayerTriggered: _handleNativePrayerTrigger,
    );

    AdhanAudioService.instance.playerStateStream.listen((_) {
      notifyListeners();
    });

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = DateTime.now();
      final dayChanged = current.year != _now.year ||
          current.month != _now.month ||
          current.day != _now.day;
      _now = current;
      if (dayChanged) {
        _recalculateForCurrentDate();
        AlarmSchedulerService.instance.scheduleUpcomingPrayers(_settings!);
      }
      notifyListeners();
    });

    _initialized = true;
    notifyListeners();

    final initialPrayer =
        await AlarmSchedulerService.instance.getInitialTriggeredPrayer();
    if (initialPrayer != null) {
      _handleNativePrayerTrigger(initialPrayer);
    }
  }

  void _handleNativePrayerTrigger(String prayerName) {
    final prayer = PrayerType.values.firstWhere(
      (p) => p.name == prayerName,
      orElse: () => PrayerType.fajr,
    );
    onOpenAlertScreen?.call(prayer);
  }

  Future<void> _refreshAudioInfo() async {
    if (_settings == null) return;
    _fajrAudioInfo =
        await AdhanAudioService.instance.getFileInfo(_settings!.fajrAudioPath);
    _generalAudioInfo = await AdhanAudioService.instance
        .getFileInfo(_settings!.generalAudioPath);
  }

  void _recalculateForCurrentDate() {
    if (_settings == null) return;
    final today = DateTime(_now.year, _now.month, _now.day);
    final tomorrow = today.add(const Duration(days: 1));
    _todayTimes = PrayerCalculator.calculateForDate(
      date: today,
      latitude: _settings!.latitude,
      longitude: _settings!.longitude,
      timezoneOffsetHours: _settings!.timezoneOffsetHours,
      method: _settings!.calculationMethod,
      madhab: _settings!.asrMadhab,
    );
    _tomorrowTimes = PrayerCalculator.calculateForDate(
      date: tomorrow,
      latitude: _settings!.latitude,
      longitude: _settings!.longitude,
      timezoneOffsetHours: _settings!.timezoneOffsetHours,
      method: _settings!.calculationMethod,
      madhab: _settings!.asrMadhab,
    );
  }

  ({
    PrayerType nextPrayer,
    DateTime nextTime,
    Duration remaining,
    double progress,
  }) get nextPrayerStatus {
    final today = _todayTimes!;
    final tomorrow = _tomorrowTimes!;

    DateTime prevTime = today.fajr.subtract(const Duration(hours: 6));
    for (int i = 0; i < PrayerType.values.length; i++) {
      final p = PrayerType.values[i];
      final t = today.timeFor(p);
      if (t.isAfter(_now)) {
        final total = t.difference(prevTime).inSeconds;
        final elapsed = _now.difference(prevTime).inSeconds;
        final progress = total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
        return (
          nextPrayer: p,
          nextTime: t,
          remaining: t.difference(_now),
          progress: progress,
        );
      }
      prevTime = t;
    }

    // After Isha: next prayer is tomorrow's Fajr
    final nextFajr = tomorrow.fajr;
    final total = nextFajr.difference(today.isha).inSeconds;
    final elapsed = _now.difference(today.isha).inSeconds;
    final progress = total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
    return (
      nextPrayer: PrayerType.fajr,
      nextTime: nextFajr,
      remaining: nextFajr.difference(_now),
      progress: progress,
    );
  }

  Future<void> toggleLanguage(bool isArabic) async {
    _settings = _settings!.copyWith(isArabic: isArabic);
    await _saveAndReschedule();
  }

  Future<void> toggle24Hour(bool value) async {
    _settings = _settings!.copyWith(use24Hour: value);
    await SettingsService.instance.save(_settings!);
    notifyListeners();
  }

  Future<void> toggleSilentMode(bool value) async {
    _settings = _settings!.copyWith(playInSilentMode: value);
    await _saveAndReschedule();
  }

  Future<void> togglePrayerEnabled(PrayerType prayer, bool enabled) async {
    final map = Map<PrayerType, bool>.from(_settings!.enabledPrayers);
    map[prayer] = enabled;
    _settings = _settings!.copyWith(enabledPrayers: map);
    await _saveAndReschedule();
  }

  Future<void> selectCity(CityLocation city) async {
    _settings = _settings!.copyWith(
      cityId: city.id,
      latitude: city.latitude,
      longitude: city.longitude,
      timezoneOffsetHours: city.timezoneOffsetHours,
      calculationMethod: city.defaultMethod,
    );
    _recalculateForCurrentDate();
    await _saveAndReschedule();
  }

  Future<void> setManualCoordinates({
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    required CalculationMethod method,
    String? customNameAr,
    String? customNameEn,
  }) async {
    _settings = _settings!.copyWith(
      clearCityId: true,
      customCityNameAr: customNameAr ?? 'موقع مخصص',
      customCityNameEn: customNameEn ?? 'Custom Location',
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: timezoneOffsetHours,
      calculationMethod: method,
    );
    _recalculateForCurrentDate();
    await _saveAndReschedule();
  }

  Future<String?> detectGpsLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _settings!.isArabic
            ? 'خدمة GPS غير مفعلة على الجهاز'
            : 'GPS location service is disabled';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return _settings!.isArabic
              ? 'تم رفض إذن الموقع'
              : 'Location permission denied';
        }
      }
      if (permission == LocationPermission.deniedForever) {
        return _settings!.isArabic
            ? 'إذن الموقع مرفوض نهائياً من الإعدادات'
            : 'Location permission permanently denied';
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final tzOffset = DateTime.now().timeZoneOffset.inMinutes / 60.0;
      await setManualCoordinates(
        latitude: pos.latitude,
        longitude: pos.longitude,
        timezoneOffsetHours: tzOffset,
        method: _settings!.calculationMethod,
        customNameAr:
            'GPS (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})',
        customNameEn:
            'GPS (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})',
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> setFajrAudio(String path) async {
    _settings = _settings!.copyWith(fajrAudioPath: path);
    await _refreshAudioInfo();
    await _saveAndReschedule();
  }

  Future<void> setGeneralAudio(String path) async {
    _settings = _settings!.copyWith(generalAudioPath: path);
    await _refreshAudioInfo();
    await _saveAndReschedule();
  }

  Future<void> stopAllActiveAdhan() async {
    await AdhanAudioService.instance.stopAudio();
    await AlarmSchedulerService.instance.stopActiveAdhan();
  }

  Future<void> _saveAndReschedule() async {
    await SettingsService.instance.save(_settings!);
    await AlarmSchedulerService.instance.scheduleUpcomingPrayers(_settings!);
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

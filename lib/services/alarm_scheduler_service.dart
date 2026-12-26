import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/prayer_models.dart';
import 'prayer_calculator.dart';
import 'settings_service.dart';

class AlarmSchedulerService {
  AlarmSchedulerService._();
  static final AlarmSchedulerService instance = AlarmSchedulerService._();

  static const MethodChannel _channel =
      MethodChannel('com.adhan.offline/alarm');

  void Function(String prayerName)? _onPrayerTriggered;

  void initialize({
    required void Function(String prayerName) onPrayerTriggered,
  }) {
    _onPrayerTriggered = onPrayerTriggered;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPrayerTriggered') {
        final prayerName = call.arguments as String?;
        if (prayerName != null) {
          _onPrayerTriggered?.call(prayerName);
        }
      }
    });
  }

  Future<String?> getInitialTriggeredPrayer() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return null;
    try {
      return await _channel.invokeMethod<String>('getInitialTriggeredPrayer');
    } catch (e) {
      debugPrint('getInitialTriggeredPrayer error: $e');
      return null;
    }
  }

  Future<void> requestPermissions() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    try {
      await _channel.invokeMethod('requestPermissions');
    } catch (e) {
      debugPrint('requestPermissions error: $e');
    }
  }

  Future<void> stopActiveAdhan() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    try {
      await _channel.invokeMethod('stopActiveAdhan');
    } catch (e) {
      debugPrint('stopActiveAdhan error: $e');
    }
  }

  Future<void> scheduleUpcomingPrayers(AppSettings settings) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;

    final now = DateTime.now();
    final alarms = <Map<String, dynamic>>[];
    int requestId = 1000;

    // Schedule 7 days ahead so daily prayer times are always queued offline.
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final date = DateTime(now.year, now.month, now.day + dayOffset);
      final dayTimes = PrayerCalculator.calculateForDate(
        date: date,
        latitude: settings.latitude,
        longitude: settings.longitude,
        timezoneOffsetHours: settings.timezoneOffsetHours,
        method: settings.calculationMethod,
        madhab: settings.asrMadhab,
      );

      for (final prayer in PrayerType.values) {
        requestId++;
        if (!(settings.enabledPrayers[prayer] ?? true)) continue;

        final triggerTime = dayTimes.timeFor(prayer);
        if (!triggerTime.isAfter(now)) continue;

        final audioPath = prayer == PrayerType.fajr
            ? settings.fajrAudioPath
            : settings.generalAudioPath;

        alarms.add({
          'id': requestId,
          'prayerName': prayer.name,
          'triggerAtMillis': triggerTime.millisecondsSinceEpoch,
          'audioPath': audioPath,
          'playInSilentMode': settings.playInSilentMode,
          'title': _notificationTitle(prayer, settings.isArabic),
          'body': _notificationBody(prayer, settings.isArabic),
        });
      }
    }

    try {
      await _channel.invokeMethod('scheduleAlarms', {
        'alarms': alarms,
        'config': {
          'latitude': settings.latitude,
          'longitude': settings.longitude,
          'timezoneOffsetHours': settings.timezoneOffsetHours,
          'methodIndex': settings.calculationMethod.index,
          'madhabIndex': settings.asrMadhab.index,
          'fajrAudioPath': settings.fajrAudioPath,
          'generalAudioPath': settings.generalAudioPath,
          'playInSilentMode': settings.playInSilentMode,
          'isArabic': settings.isArabic,
          'enabledFajr': settings.enabledPrayers[PrayerType.fajr] ?? true,
          'enabledDhuhr': settings.enabledPrayers[PrayerType.dhuhr] ?? true,
          'enabledAsr': settings.enabledPrayers[PrayerType.asr] ?? true,
          'enabledMaghrib': settings.enabledPrayers[PrayerType.maghrib] ?? true,
          'enabledIsha': settings.enabledPrayers[PrayerType.isha] ?? true,
        },
      });
    } catch (e) {
      debugPrint('scheduleAlarms error: $e');
    }
  }

  String _notificationTitle(PrayerType prayer, bool isArabic) {
    if (isArabic) {
      switch (prayer) {
        case PrayerType.fajr:
          return 'حان الآن موعد صلاة الفجر';
        case PrayerType.dhuhr:
          return 'حان الآن موعد صلاة الظهر';
        case PrayerType.asr:
          return 'حان الآن موعد صلاة العصر';
        case PrayerType.maghrib:
          return 'حان الآن موعد صلاة المغرب';
        case PrayerType.isha:
          return 'حان الآن موعد صلاة العشاء';
      }
    }
    switch (prayer) {
      case PrayerType.fajr:
        return 'Fajr Prayer Time';
      case PrayerType.dhuhr:
        return 'Dhuhr Prayer Time';
      case PrayerType.asr:
        return 'Asr Prayer Time';
      case PrayerType.maghrib:
        return 'Maghrib Prayer Time';
      case PrayerType.isha:
        return 'Isha Prayer Time';
    }
  }

  String _notificationBody(PrayerType prayer, bool isArabic) {
    final info = prayerMetadata[prayer]!;
    if (isArabic) {
      return 'صلاة ${ _arabicName(prayer) } • ${info.fardRakaat} ركعات فرض';
    }
    return '${prayer.name[0].toUpperCase()}${prayer.name.substring(1)} • ${info.fardRakaat} Fard Rakaat';
  }

  String _arabicName(PrayerType prayer) {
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
}

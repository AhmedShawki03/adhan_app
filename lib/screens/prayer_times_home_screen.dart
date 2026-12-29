import 'package:flutter/material.dart';

import '../models/prayer_models.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/location_picker_sheet.dart';
import 'adhan_settings_screen.dart';

class PrayerTimesHomeScreen extends StatelessWidget {
  const PrayerTimesHomeScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    final settings = controller.settings;
    final dayTimes = controller.todayTimes;
    final status = controller.nextPrayerStatus;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar: Location + Settings gear button
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) =>
                              LocationPickerSheet(controller: controller),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.sageAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                settings.locationTitle(settings.isArabic),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AdhanSettingsScreen(controller: controller),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(
                        Icons.settings,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Date Row: Hijri + Gregorian
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.formatHijriDate(dayTimes.hijriDate),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    strings.formatGregorianDate(dayTimes.date),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Next Prayer Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.sageSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.nextPrayer,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          strings.formatTime(
                            status.nextTime,
                            use24Hour: settings.use24Hour,
                          ),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            strings.prayerWithPrefix(status.nextPrayer),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          strings.formatCountdown(status.remaining),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: status.progress,
                        minHeight: 8,
                        backgroundColor: AppColors.cardWhite,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.terracotta,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.remainingForAdhan,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.todaysPrayers,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    strings.toggleAdhanHint,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 5 Prayer Cards
              for (final prayer in PrayerType.values) ...[
                _PrayerRowCard(
                  prayer: prayer,
                  timeText: strings.formatTime(
                    dayTimes.timeFor(prayer),
                    use24Hour: settings.use24Hour,
                  ),
                  nameText: strings.prayerName(prayer),
                  nextBadgeText: strings.nextBadge,
                  isNext: status.nextPrayer == prayer,
                  isEnabled: settings.enabledPrayers[prayer] ?? true,
                  onToggle: (val) =>
                      controller.togglePrayerEnabled(prayer, val),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerRowCard extends StatelessWidget {
  const _PrayerRowCard({
    required this.prayer,
    required this.timeText,
    required this.nameText,
    required this.nextBadgeText,
    required this.isNext,
    required this.isEnabled,
    required this.onToggle,
  });

  final PrayerType prayer;
  final String timeText;
  final String nameText;
  final String nextBadgeText;
  final bool isNext;
  final bool isEnabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final iconData = _iconForPrayer(prayer);
    final iconBoxColor = isNext
        ? AppColors.cardWhite
        : (prayer == PrayerType.fajr || prayer == PrayerType.maghrib)
            ? AppColors.warmBeige
            : AppColors.coolGrayBox;
    final iconColor = isNext
        ? AppColors.sageAccent
        : (prayer == PrayerType.fajr || prayer == PrayerType.maghrib)
            ? const Color(0xFF4A372B)
            : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isNext ? AppColors.sageSurface : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext ? AppColors.sageBorder : AppColors.cardBorder,
          width: isNext ? 1.3 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBoxColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      nameText,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (isNext) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          nextBadgeText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  timeText,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: onToggle,
            activeTrackColor: AppColors.slateBlue,
            activeThumbColor: Colors.white,
            inactiveTrackColor: AppColors.switchInactiveTrack,
            inactiveThumbColor: AppColors.switchInactiveThumb,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  IconData _iconForPrayer(PrayerType p) {
    switch (p) {
      case PrayerType.fajr:
        return Icons.wb_twilight_rounded;
      case PrayerType.dhuhr:
        return Icons.wb_sunny_outlined;
      case PrayerType.asr:
        return Icons.wb_sunny_rounded;
      case PrayerType.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerType.isha:
        return Icons.bedtime_outlined;
    }
  }
}

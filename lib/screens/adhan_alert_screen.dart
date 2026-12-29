import 'package:flutter/material.dart';

import '../models/prayer_models.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';

class AdhanAlertScreen extends StatelessWidget {
  const AdhanAlertScreen({
    super.key,
    required this.controller,
    required this.prayer,
  });

  final AppController controller;
  final PrayerType prayer;

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    final settings = controller.settings;
    final info = prayerMetadata[prayer]!;
    final dayTimes = controller.todayTimes;
    final status = controller.nextPrayerStatus;
    final prayerTime = dayTimes.timeFor(prayer);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Top hero image with smooth gradient fade & time pill
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.41,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  info.imageAsset,
                  fit: BoxFit.cover,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.45, 0.85, 1.0],
                        colors: [
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.78),
                          AppColors.background,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      strings.formatTime(
                        prayerTime,
                        use24Hour: settings.use24Hour,
                      ),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Fard rakaat pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.mosque_outlined,
                          size: 16,
                          color: Color(0xFF4A372B),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          strings.fardBadge(prayer),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Main announcement title
                  Text(
                    strings.prayerNowTitle(prayer),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Sunnah card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                strings.sunnahSectionTitle(prayer),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              strings.rakaatCountLabel(info.totalSunnah),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (info.sunnahBefore > 0) ...[
                          _SunnahRow(
                            label: prayer == PrayerType.asr
                                ? strings.asrSunnahNote
                                : strings.sunnahBeforeLabel(info.sunnahBefore),
                            count: info.sunnahBefore,
                            backgroundColor: AppColors.sageSurface,
                            dotColor: AppColors.sageAccent,
                          ),
                          if (info.sunnahAfter > 0) const SizedBox(height: 10),
                        ],
                        if (info.sunnahAfter > 0)
                          _SunnahRow(
                            label: strings.sunnahAfterLabel(info.sunnahAfter),
                            count: info.sunnahAfter,
                            backgroundColor: AppColors.warmBeige,
                            dotColor: AppColors.terracotta,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Next prayer pill + Close button
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.coolGrayBox,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${strings.upcomingPrefix} ${strings.prayerName(status.nextPrayer)} ${strings.formatTime(status.nextTime, use24Hour: settings.use24Hour)} • ${strings.remainingShort} ${strings.formatCountdown(status.remaining)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await controller.stopAllActiveAdhan();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(
                      strings.close,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slateBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 34,
                        vertical: 14,
                      ),
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SunnahRow extends StatelessWidget {
  const _SunnahRow({
    required this.label,
    required this.count,
    required this.backgroundColor,
    required this.dotColor,
  });

  final String label;
  final int count;
  final Color backgroundColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              count,
              (_) => Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

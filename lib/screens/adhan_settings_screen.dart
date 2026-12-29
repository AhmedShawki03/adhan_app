import 'package:flutter/material.dart';

import '../models/prayer_models.dart';
import '../services/adhan_audio_service.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/location_picker_sheet.dart';
import 'adhan_alert_screen.dart';

class AdhanSettingsScreen extends StatelessWidget {
  const AdhanSettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final strings = controller.strings;
        final settings = controller.settings;
        final fajrInfo = controller.fajrAudioInfo;
        final generalInfo = controller.generalAudioInfo;
        final activePreview = AdhanAudioService.instance.currentlyPlayingPath;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          AdhanAudioService.instance.stopAudio();
                          Navigator.of(context).pop();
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
                            Icons.arrow_back,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        strings.settingsTitle,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Section 1: Adhan Sounds
                  Text(
                    strings.deviceAdhanSounds,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.deviceAdhanSubtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.adhanFolderNote,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.sageAccent,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Fajr Adhan Card
                  _AudioSelectionCard(
                    title: strings.fajrAdhan,
                    fileName:
                        fajrInfo?.name ?? AdhanAudioService.defaultFajrFileName,
                    fileSize: fajrInfo?.formattedSize ?? '',
                    fileIconColor: AppColors.sageAccent,
                    pickButtonColor: AppColors.warmBeige,
                    pickButtonLabel: strings.chooseFromMobile,
                    previewLabel: activePreview == settings.fajrAudioPath
                        ? strings.stopPreview
                        : strings.preview,
                    isPlaying: activePreview == settings.fajrAudioPath,
                    onPick: () => _openAudioPicker(
                      context,
                      isFajr: true,
                      currentPath: settings.fajrAudioPath,
                    ),
                    onPreview: () => AdhanAudioService.instance
                        .togglePreview(settings.fajrAudioPath),
                  ),
                  const SizedBox(height: 14),

                  // General Adhan Card
                  _AudioSelectionCard(
                    title: strings.otherPrayersAdhan,
                    fileName: generalInfo?.name ??
                        AdhanAudioService.defaultGeneralFileName,
                    fileSize: generalInfo?.formattedSize ?? '',
                    fileIconColor: AppColors.slateBlue,
                    pickButtonColor: AppColors.sageSurface,
                    pickButtonLabel: strings.chooseFromMobile,
                    previewLabel: activePreview == settings.generalAudioPath
                        ? strings.stopPreview
                        : strings.preview,
                    isPlaying: activePreview == settings.generalAudioPath,
                    onPick: () => _openAudioPicker(
                      context,
                      isFajr: false,
                      currentPath: settings.generalAudioPath,
                    ),
                    onPreview: () => AdhanAudioService.instance
                        .togglePreview(settings.generalAudioPath),
                  ),
                  const SizedBox(height: 26),

                  // Section 2: Preferences
                  Text(
                    strings.preferences,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Language Toggle Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.language,
                          color: AppColors.slateBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.appLanguage,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.coolGrayBox,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _LangPill(
                                label: 'العربية',
                                selected: settings.isArabic,
                                onTap: () => controller.toggleLanguage(true),
                              ),
                              _LangPill(
                                label: 'English',
                                selected: !settings.isArabic,
                                onTap: () => controller.toggleLanguage(false),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // City (Local Calc) Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.cityLocalCalc,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                strings.calculatedOffline,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) =>
                                  LocationPickerSheet(controller: controller),
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.coolGrayBox,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              settings.cityShortName(settings.isArabic),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 24-Hour Format Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.format24Hour,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Switch(
                          value: settings.use24Hour,
                          onChanged: controller.toggle24Hour,
                          activeTrackColor: AppColors.slateBlue,
                          activeThumbColor: Colors.white,
                          inactiveTrackColor: AppColors.switchInactiveTrack,
                          inactiveThumbColor: AppColors.switchInactiveThumb,
                          trackOutlineColor:
                              WidgetStateProperty.all(Colors.transparent),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Silent Mode Bypass Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.alertInSilentMode,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                strings.alertInSilentSubtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Switch(
                          value: settings.playInSilentMode,
                          onChanged: controller.toggleSilentMode,
                          activeTrackColor: AppColors.slateBlue,
                          activeThumbColor: Colors.white,
                          inactiveTrackColor: AppColors.switchInactiveTrack,
                          inactiveThumbColor: AppColors.switchInactiveThumb,
                          trackOutlineColor:
                              WidgetStateProperty.all(Colors.transparent),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Optional preview button for Adhan Alert screen
                  OutlinedButton.icon(
                    onPressed: () {
                      final next = controller.nextPrayerStatus.nextPrayer;
                      final audioPath = next == PrayerType.fajr
                          ? settings.fajrAudioPath
                          : settings.generalAudioPath;
                      AdhanAudioService.instance.playFile(audioPath);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdhanAlertScreen(
                            controller: controller,
                            prayer: next,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: Text(strings.testAlertScreen),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.slateBlue,
                      side: const BorderSide(color: AppColors.cardBorder),
                      backgroundColor: AppColors.cardWhite,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAudioPicker(
    BuildContext context, {
    required bool isFajr,
    required String currentPath,
  }) async {
    final files = await AdhanAudioService.instance.listAvailableAudioFiles();
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final strings = controller.strings;
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.pickFromFolder,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final imported = await AdhanAudioService.instance
                          .pickAndImportAudioFile();
                      if (imported != null) {
                        if (isFajr) {
                          await controller.setFajrAudio(imported.path);
                        } else {
                          await controller.setGeneralAudio(imported.path);
                        }
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      }
                    },
                    icon: const Icon(Icons.folder_open),
                    label: Text(strings.importFromDevice),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slateBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: files.length,
                  separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final f = files[idx];
                    final selected = f.path == currentPath;
                    return InkWell(
                      onTap: () async {
                        if (isFajr) {
                          await controller.setFajrAudio(f.path);
                        } else {
                          await controller.setGeneralAudio(f.path);
                        }
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.sageSurface
                              : AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.sageBorder
                                : AppColors.cardBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.audio_file_outlined,
                              color: selected
                                  ? AppColors.sageAccent
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    f.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    f.formattedSize,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.sageAccent,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AudioSelectionCard extends StatelessWidget {
  const _AudioSelectionCard({
    required this.title,
    required this.fileName,
    required this.fileSize,
    required this.fileIconColor,
    required this.pickButtonColor,
    required this.pickButtonLabel,
    required this.previewLabel,
    required this.isPlaying,
    required this.onPick,
    required this.onPreview,
  });

  final String title;
  final String fileName;
  final String fileSize;
  final Color fileIconColor;
  final Color pickButtonColor;
  final String pickButtonLabel;
  final String previewLabel;
  final bool isPlaying;
  final VoidCallback onPick;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.coolGrayBox,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.audio_file_outlined, size: 18, color: fileIconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    fileName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (fileSize.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    fileSize,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: onPick,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: pickButtonColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.folder_outlined,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          pickButtonLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: InkWell(
                  onTap: onPreview,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.coolGrayBox,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isPlaying ? Icons.stop : Icons.play_arrow,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          previewLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.slateBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

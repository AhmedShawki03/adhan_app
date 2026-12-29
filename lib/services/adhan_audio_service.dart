import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class AdhanAudioFile {
  const AdhanAudioFile({
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.isDefaultFajr,
    required this.isDefaultGeneral,
  });

  final String name;
  final String path;
  final int sizeBytes;
  final bool isDefaultFajr;
  final bool isDefaultGeneral;

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class AdhanAudioService {
  AdhanAudioService._();
  static final AdhanAudioService instance = AdhanAudioService._();

  static const String folderName = 'أصوات الاذان';
  static const String defaultFajrFileName = 'azanFajr.mp3';
  static const String defaultGeneralFileName = 'azan.mp3';

  final AudioPlayer _player = AudioPlayer();
  String? _currentlyPlayingPath;
  Directory? _adhanDir;

  String? get currentlyPlayingPath => _currentlyPlayingPath;
  Stream<PlayerState> get playerStateStream => _player.onPlayerStateChanged;

  Future<Directory> getAdhanDirectory() async {
    if (_adhanDir != null && await _adhanDir!.exists()) {
      return _adhanDir!;
    }

    Directory baseDir;
    if (Platform.isAndroid) {
      baseDir = (await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory();
    } else {
      baseDir = await getApplicationDocumentsDirectory();
    }

    final target = Directory('${baseDir.path}/$folderName');
    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    _adhanDir = target;
    return target;
  }

  Future<({String fajrPath, String generalPath})>
      ensureDefaultsExtracted() async {
    final dir = await getAdhanDirectory();
    final fajrFile = File('${dir.path}/$defaultFajrFileName');
    final generalFile = File('${dir.path}/$defaultGeneralFileName');

    if (!await fajrFile.exists()) {
      final bytes = await rootBundle.load('assets/audio/$defaultFajrFileName');
      await fajrFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    }
    if (!await generalFile.exists()) {
      final bytes =
          await rootBundle.load('assets/audio/$defaultGeneralFileName');
      await generalFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    }

    return (fajrPath: fajrFile.path, generalPath: generalFile.path);
  }

  Future<List<AdhanAudioFile>> listAvailableAudioFiles() async {
    final dir = await getAdhanDirectory();
    final entities = await dir.list().toList();
    const allowedExt = {'.mp3', '.wav', '.m4a', '.aac', '.ogg', '.flac'};

    final files = <AdhanAudioFile>[];
    for (final entity in entities) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      final lower = name.toLowerCase();
      if (!allowedExt.any((ext) => lower.endsWith(ext))) continue;

      final stat = await entity.stat();
      files.add(
        AdhanAudioFile(
          name: name,
          path: entity.path,
          sizeBytes: stat.size,
          isDefaultFajr: name == defaultFajrFileName,
          isDefaultGeneral: name == defaultGeneralFileName,
        ),
      );
    }

    files.sort((a, b) => a.name.compareTo(b.name));
    return files;
  }

  Future<AdhanAudioFile?> pickAndImportAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;

    final picked = result.files.first;
    final sourcePath = picked.path;
    if (sourcePath == null) return null;

    final dir = await getAdhanDirectory();
    final targetPath = '${dir.path}/${picked.name}';
    final sourceFile = File(sourcePath);

    if (sourceFile.path != targetPath) {
      await sourceFile.copy(targetPath);
    }

    final targetFile = File(targetPath);
    final stat = await targetFile.stat();
    return AdhanAudioFile(
      name: picked.name,
      path: targetFile.path,
      sizeBytes: stat.size,
      isDefaultFajr: picked.name == defaultFajrFileName,
      isDefaultGeneral: picked.name == defaultGeneralFileName,
    );
  }

  Future<AdhanAudioFile?> getFileInfo(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final name = file.uri.pathSegments.last;
      final stat = await file.stat();
      return AdhanAudioFile(
        name: name,
        path: file.path,
        sizeBytes: stat.size,
        isDefaultFajr: name == defaultFajrFileName,
        isDefaultGeneral: name == defaultGeneralFileName,
      );
    } catch (e) {
      debugPrint('Failed to stat audio file: $e');
      return null;
    }
  }

  Future<void> togglePreview(String filePath) async {
    if (_currentlyPlayingPath == filePath) {
      await stopAudio();
      return;
    }
    await playFile(filePath);
  }

  Future<void> playFile(String filePath) async {
    await _player.stop();
    _currentlyPlayingPath = filePath;
    final file = File(filePath);
    if (await file.exists()) {
      await _player.play(DeviceFileSource(filePath));
    } else {
      await _player.play(AssetSource('audio/$defaultGeneralFileName'));
    }
    _player.onPlayerComplete.listen((_) {
      _currentlyPlayingPath = null;
    });
  }

  Future<void> stopAudio() async {
    _currentlyPlayingPath = null;
    await _player.stop();
  }
}

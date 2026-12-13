import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

enum CropAspectPreset {
  phoneTall('9:19.5 Lock', 9 / 19.5),
  standardPortrait('9:16 HD', 9 / 16),
  classic('3:4 Frame', 3 / 4),
  square('1:1 Square', 1.0);

  final String label;
  final double aspectRatio;
  const CropAspectPreset(this.label, this.aspectRatio);
}

class LocalImageService {
  /// Downloads remote image bytes (or reads local file), applies crop, resize,
  /// brightness/contrast/saturation/blur/dark-dimming via `package:image`,
  /// encodes as JPG, and saves to `getTemporaryDirectory()`.
  static Future<File?> downloadAndCropWallpaper({
    required String imageUrl,
    String? localSourcePath,
    required String filePrefix,
    required CropAspectPreset preset,
    int targetWidth = 1080,
    bool applyDarkDimming = false,
    double brightness = 1.0,
    double contrast = 1.0,
    double saturation = 1.0,
    int blurRadius = 0,
  }) async {
    try {
      Uint8List bytes;
      if (localSourcePath != null && File(localSourcePath).existsSync()) {
        bytes = await File(localSourcePath).readAsBytes();
      } else {
        final response = await http
            .get(Uri.parse(imageUrl))
            .timeout(const Duration(seconds: 25));
        if (response.statusCode != 200) return null;
        bytes = response.bodyBytes;
      }

      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;

      final srcW = decoded.width;
      final srcH = decoded.height;
      final currentRatio = srcW / srcH;

      int cropW = srcW;
      int cropH = srcH;
      int cropX = 0;
      int cropY = 0;

      if (currentRatio > preset.aspectRatio) {
        cropW = (srcH * preset.aspectRatio).round().clamp(1, srcW);
        cropX = ((srcW - cropW) / 2).round();
      } else {
        cropH = (srcW / preset.aspectRatio).round().clamp(1, srcH);
        cropY = ((srcH - cropH) / 2).round();
      }

      img.Image processed = img.copyCrop(
        decoded,
        x: cropX,
        y: cropY,
        width: cropW,
        height: cropH,
      );

      if (processed.width > targetWidth) {
        processed = img.copyResize(processed, width: targetWidth);
      }

      final effectiveBrightness =
          applyDarkDimming ? (brightness * 0.80) : brightness;

      if (effectiveBrightness != 1.0 || contrast != 1.0 || saturation != 1.0) {
        processed = img.adjustColor(
          processed,
          brightness: effectiveBrightness,
          contrast: contrast,
          saturation: saturation,
        );
      }

      if (blurRadius > 0) {
        processed = img.gaussianBlur(processed, radius: blurRadius.clamp(1, 20));
      }

      final jpgBytes = img.encodeJpg(processed, quality: 94);
      return saveBytesToTemp(jpgBytes, filePrefix: '${filePrefix}_${preset.name}');
    } catch (_) {
      return null;
    }
  }

  /// Saves raw PNG/JPG bytes (e.g. from Vitra Studio canvas render) into temp storage.
  static Future<File?> saveBytesToTemp(
    List<int> bytes, {
    required String filePrefix,
    String extension = 'jpg',
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final outDir = Directory('${tempDir.path}/vitra_exports');
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }

      final safePrefix = filePrefix.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final filePath =
          '${outDir.path}/${safePrefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  static Future<double> calculateCacheSizeMB() async {
    try {
      final tempDir = await getTemporaryDirectory();
      int totalBytes = 0;
      if (await tempDir.exists()) {
        await for (final entity
            in tempDir.list(recursive: true, followLinks: false)) {
          if (entity is File) {
            totalBytes += await entity.length();
          }
        }
      }
      return totalBytes / (1024 * 1024);
    } catch (_) {
      return 0.0;
    }
  }

  static Future<void> clearAllCache() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await for (final entity in tempDir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}
  }
}
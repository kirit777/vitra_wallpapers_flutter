import 'dart:io';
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
  /// Downloads image bytes, decodes via `package:image`, crops & resizes locally,
  /// encodes as JPG, and saves to `getTemporaryDirectory()`.
  static Future<File?> downloadAndCropWallpaper({
    required String imageUrl,
    required String filePrefix,
    required CropAspectPreset preset,
    int targetWidth = 1080,
    bool applyDarkDimming = false,
  }) async {
    try {
      final response = await http
          .get(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;

      final decoded = img.decodeImage(response.bodyBytes);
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

      if (applyDarkDimming) {
        processed = img.adjustColor(processed, brightness: 0.82, contrast: 1.06);
      }

      final jpgBytes = img.encodeJpg(processed, quality: 92);
      final tempDir = await getTemporaryDirectory();
      final outDir = Directory('${tempDir.path}/vitra_exports');
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }

      final filePath =
          '${outDir.path}/${filePrefix}_${preset.name}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(filePath);
      await file.writeAsBytes(jpgBytes, flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Computes total size of temporary & cached image files in MB.
  static Future<double> calculateCacheSizeMB() async {
    try {
      final tempDir = await getTemporaryDirectory();
      int totalBytes = 0;
      if (await tempDir.exists()) {
        await for (final entity in tempDir.list(recursive: true, followLinks: false)) {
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

  /// Clears in-memory Flutter image cache and temporary cached disk files.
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
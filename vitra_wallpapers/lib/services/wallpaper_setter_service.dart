import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum WallpaperTarget {
  home(1, 'Home Screen'),
  lock(2, 'Lock Screen'),
  both(3, 'Home & Lock Screens');

  final int code;
  final String label;
  const WallpaperTarget(this.code, this.label);

  static WallpaperTarget fromCode(int code) {
    return switch (code) {
      1 => WallpaperTarget.home,
      2 => WallpaperTarget.lock,
      _ => WallpaperTarget.both,
    };
  }
}

class WallpaperSetResult {
  final bool success;
  final String message;

  const WallpaperSetResult({required this.success, required this.message});
}

class WallpaperSetterService {
  static const MethodChannel _channel =
      MethodChannel('com.vitra.wallpapers/wallpaper');

  static Future<WallpaperSetResult> applyFromFile({
    required File file,
    required WallpaperTarget target,
  }) async {
    if (kIsWeb) {
      return const WallpaperSetResult(
        success: false,
        message: 'Setting device wallpaper requires running on an Android phone.',
      );
    }

    if (!Platform.isAndroid) {
      return WallpaperSetResult(
        success: false,
        message:
            'Saved locally (${file.path.split('/').last}). Direct OS wallpaper setting works on Android.',
      );
    }

    try {
      final applied = await _channel.invokeMethod<bool>('setWallpaper', {
        'filePath': file.path,
        'location': target.code,
      });

      if (applied == true) {
        return WallpaperSetResult(
          success: true,
          message: 'Wallpaper applied to ${target.label}!',
        );
      }
      return const WallpaperSetResult(
        success: false,
        message: 'Android could not update the wallpaper. Please try again.',
      );
    } on PlatformException catch (e) {
      return WallpaperSetResult(
        success: false,
        message: e.message ?? 'Could not apply wallpaper on this device.',
      );
    } catch (e) {
      return WallpaperSetResult(
        success: false,
        message: 'Error setting wallpaper: $e',
      );
    }
  }

  /// Syncs priority-ordered rules JSON to Android background AlarmManager/Receiver.
  static Future<void> syncAutoRotateConfig({
    required String configJson,
    required bool hasActive,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('syncAutoRotateConfig', {
        'configJson': configJson,
        'hasActive': hasActive,
      });
    } catch (_) {}
  }
}
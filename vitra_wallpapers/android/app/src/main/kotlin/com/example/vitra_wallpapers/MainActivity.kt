package com.example.vitra_wallpapers

import android.app.WallpaperManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val channelName = "com.vitra.wallpapers/wallpaper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setWallpaper" -> {
                        val filePath = call.argument<String>("filePath")
                        val location = call.argument<Int>("location") ?: 3

                        if (filePath.isNullOrEmpty()) {
                            result.error("INVALID_PATH", "Wallpaper file path is missing.", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            try {
                                val file = File(filePath)
                                if (!file.exists()) {
                                    runOnUiThread {
                                        result.error("NOT_FOUND", "Wallpaper file does not exist.", null)
                                    }
                                    return@Thread
                                }

                                val wallpaperManager = WallpaperManager.getInstance(applicationContext)
                                FileInputStream(file).use { stream ->
                                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                        val flags = when (location) {
                                            1 -> WallpaperManager.FLAG_SYSTEM
                                            2 -> WallpaperManager.FLAG_LOCK
                                            else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                        }
                                        wallpaperManager.setStream(stream, null, true, flags)
                                    } else {
                                        wallpaperManager.setStream(stream)
                                    }
                                }
                                runOnUiThread { result.success(true) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("SET_FAILED", e.localizedMessage ?: "Failed to set wallpaper", null)
                                }
                            }
                        }.start()
                    }

                    "syncAutoRotateConfig" -> {
                        val configJson = call.argument<String>("configJson") ?: "{}"
                        val hasActive = call.argument<Boolean>("hasActive") ?: false
                        if (hasActive) {
                            VitraWallpaperReceiver.saveConfigAndSchedule(applicationContext, configJson)
                        } else {
                            VitraWallpaperReceiver.cancelSchedule(applicationContext)
                        }
                        result.success(true)
                    }

                    "runAutoRotateNow" -> {
                        Thread {
                            val applied = VitraWallpaperReceiver.evaluateAndApply(
                                applicationContext,
                                forceNow = true
                            )
                            runOnUiThread { result.success(applied) }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
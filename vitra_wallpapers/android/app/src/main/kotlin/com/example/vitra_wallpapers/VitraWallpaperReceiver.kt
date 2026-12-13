package com.example.vitra_wallpapers

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.WallpaperManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileInputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.Calendar

class VitraWallpaperReceiver : BroadcastReceiver() {

    companion object {
        const val PREFS_NAME = "vitra_auto_rotate_prefs"
        const val KEY_CONFIG_JSON = "config_json"
        const val KEY_LAST_RULE_ID = "last_rule_id"
        const val KEY_LAST_APPLIED_MS = "last_applied_ms"
        const val KEY_RULE_INDICES_JSON = "rule_indices_json"
        private const val ACTION_ROTATE = "com.vitra.wallpapers.ACTION_AUTO_ROTATE"
        private const val REQUEST_CODE = 9402

        fun saveConfigAndSchedule(context: Context, configJson: String) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putString(KEY_CONFIG_JSON, configJson).apply()
            scheduleNextCheck(context, delayMinutes = 1)
        }

        fun scheduleNextCheck(context: Context, delayMinutes: Int = 5) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, VitraWallpaperReceiver::class.java).apply {
                action = ACTION_ROTATE
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0

            val pendingIntent = PendingIntent.getBroadcast(context, REQUEST_CODE, intent, flags)
            val triggerAt = System.currentTimeMillis() + (delayMinutes.coerceIn(1, 15) * 60_000L)

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
                } else {
                    alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
                }
            } catch (_: Exception) {
                alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
            }
        }

        fun cancelSchedule(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, VitraWallpaperReceiver::class.java).apply {
                action = ACTION_ROTATE
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
            val pendingIntent = PendingIntent.getBroadcast(context, REQUEST_CODE, intent, flags)
            alarmManager.cancel(pendingIntent)
        }

        /**
         * Evaluates priority-ordered rules against current time.
         * Returns true if a wallpaper was applied.
         */
        fun evaluateAndApply(context: Context, forceNow: Boolean): Boolean {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val rawConfig = prefs.getString(KEY_CONFIG_JSON, null) ?: return false

            val config = try {
                JSONObject(rawConfig)
            } catch (_: Exception) {
                return false
            }

            val now = Calendar.getInstance()
            val nowMs = System.currentTimeMillis()
            val calDay = now.get(Calendar.DAY_OF_WEEK)
            // Convert Android Sunday=1..Saturday=7 -> ISO Monday=1..Sunday=7 (matches Dart DateTime.weekday)
            val isoWeekday = if (calDay == Calendar.SUNDAY) 7 else calDay - 1
            val nowMinutes = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)

            val rules = config.optJSONArray("rules") ?: JSONArray()
            var winningRule: JSONObject? = null

            // Rules are stored in priority order: index 0 = Priority #1 (highest)
            for (i in 0 until rules.length()) {
                val rule = rules.optJSONObject(i) ?: continue
                if (!rule.optBoolean("isEnabled", false)) continue
                val wallpapers = rule.optJSONArray("wallpapers") ?: continue
                if (wallpapers.length() == 0) continue

                if (matchesSchedule(rule, isoWeekday, nowMinutes)) {
                    winningRule = rule
                    break
                }
            }

            // Fallback to "All Favorites Mix" if no custom rule matches right now
            if (winningRule == null && config.optBoolean("fallbackEnabled", false)) {
                val fallbackWallpapers = config.optJSONArray("fallbackWallpapers")
                if (fallbackWallpapers != null && fallbackWallpapers.length() > 0) {
                    winningRule = JSONObject().apply {
                        put("id", "__favorites_mix__")
                        put("intervalMinutes", config.optInt("fallbackIntervalMinutes", 60))
                        put("targetLocation", 3)
                        put("wallpapers", fallbackWallpapers)
                    }
                }
            }

            if (winningRule == null) return false

            val ruleId = winningRule.optString("id")
            val wallpapers = winningRule.optJSONArray("wallpapers") ?: return false
            if (wallpapers.length() == 0) return false

            val intervalMinutes = winningRule.optInt("intervalMinutes", 60).coerceAtLeast(1)
            val targetLocation = winningRule.optInt("targetLocation", 3)

            val lastRuleId = prefs.getString(KEY_LAST_RULE_ID, "") ?: ""
            val lastAppliedMs = prefs.getLong(KEY_LAST_APPLIED_MS, 0L)
            val indicesObj = try {
                JSONObject(prefs.getString(KEY_RULE_INDICES_JSON, "{}") ?: "{}")
            } catch (_: Exception) {
                JSONObject()
            }

            val isRuleSwitch = ruleId != lastRuleId
            val elapsedMs = nowMs - lastAppliedMs
            val intervalMs = intervalMinutes * 60_000L

            val shouldApply = forceNow ||
                isRuleSwitch ||
                (wallpapers.length() > 1 && elapsedMs >= intervalMs)

            if (!shouldApply) return false

            val prevIndex = indicesObj.optInt(ruleId, -1)
            val nextIndex = if (wallpapers.length() == 1) {
                0
            } else {
                (prevIndex + 1) % wallpapers.length()
            }

            val item = wallpapers.optJSONObject(nextIndex) ?: return false
            val localPath = item.optString("localFilePath", "")
            val remoteUrl = item.optString("large2xUrl", "")

            val applied = applyWallpaperStream(context, localPath, remoteUrl, targetLocation)
            if (applied) {
                indicesObj.put(ruleId, nextIndex)
                prefs.edit()
                    .putString(KEY_LAST_RULE_ID, ruleId)
                    .putLong(KEY_LAST_APPLIED_MS, nowMs)
                    .putString(KEY_RULE_INDICES_JSON, indicesObj.toString())
                    .apply()
            }
            return applied
        }

        private fun matchesSchedule(rule: JSONObject, isoWeekday: Int, nowMinutes: Int): Boolean {
            val days = rule.optJSONArray("weekdays") ?: return false
            var dayMatches = false
            for (d in 0 until days.length()) {
                if (days.optInt(d) == isoWeekday) {
                    dayMatches = true
                    break
                }
            }
            if (!dayMatches) return false

            if (rule.optBoolean("allDay", true)) return true

            val start = rule.optInt("startMinutes", 0)
            val end = rule.optInt("endMinutes", 1439)
            return if (start <= end) {
                nowMinutes in start until end
            } else {
                // Overnight window (e.g. 10:00 PM -> 6:00 AM)
                nowMinutes >= start || nowMinutes < end
            }
        }

        private fun applyWallpaperStream(
            context: Context,
            localPath: String,
            remoteUrl: String,
            location: Int
        ): Boolean {
            val manager = WallpaperManager.getInstance(context.applicationContext)
            val flags = when (location) {
                1 -> WallpaperManager.FLAG_SYSTEM
                2 -> WallpaperManager.FLAG_LOCK
                else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
            }

            // 1) Try local cached file first (instant + works offline)
            if (localPath.isNotEmpty()) {
                val file = File(localPath)
                if (file.exists() && file.length() > 0) {
                    return try {
                        FileInputStream(file).use { stream ->
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                manager.setStream(stream, null, true, flags)
                            } else {
                                manager.setStream(stream)
                            }
                        }
                        true
                    } catch (_: Exception) {
                        false
                    }
                }
            }

            // 2) Fallback: stream directly from Pexels URL
            if (remoteUrl.isNotEmpty()) {
                var conn: HttpURLConnection? = null
                return try {
                    conn = (URL(remoteUrl).openConnection() as HttpURLConnection).apply {
                        connectTimeout = 15000
                        readTimeout = 20000
                        instanceFollowRedirects = true
                        connect()
                    }
                    if (conn.responseCode == HttpURLConnection.HTTP_OK) {
                        conn.inputStream.use { stream ->
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                manager.setStream(stream, null, true, flags)
                            } else {
                                manager.setStream(stream)
                            }
                        }
                        true
                    } else {
                        false
                    }
                } catch (_: Exception) {
                    false
                } finally {
                    conn?.disconnect()
                }
            }

            return false
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val pendingResult = goAsync()
        Thread {
            try {
                evaluateAndApply(context.applicationContext, forceNow = false)
                scheduleNextCheck(context.applicationContext, delayMinutes = 5)
            } finally {
                pendingResult.finish()
            }
        }.start()
    }
}
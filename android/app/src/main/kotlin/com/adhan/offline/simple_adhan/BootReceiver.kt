package com.adhan.offline.simple_adhan

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            AlarmSchedulerHelper.rescheduleFromStorage(context)
        }
    }
}

object AlarmSchedulerHelper {
    private const val PREFS_NAME = "adhan_native_alarms"
    private const val KEY_ALARMS = "scheduled_alarms_json"
    private const val KEY_IDS = "scheduled_alarm_ids_json"

    fun saveAndSchedule(context: Context, alarms: List<Map<String, Any?>>) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        cancelExisting(context)

        val jsonArray = JSONArray()
        val idsArray = JSONArray()
        val now = System.currentTimeMillis()

        for (alarm in alarms) {
            val id = (alarm["id"] as? Number)?.toInt() ?: continue
            val triggerAt = (alarm["triggerAtMillis"] as? Number)?.toLong() ?: continue
            if (triggerAt <= now) continue

            val prayerName = alarm["prayerName"] as? String ?: "fajr"
            val audioPath = alarm["audioPath"] as? String ?: ""
            val silentBypass = alarm["playInSilentMode"] as? Boolean ?: true
            val title = alarm["title"] as? String ?: ""
            val body = alarm["body"] as? String ?: ""

            val obj = org.json.JSONObject().apply {
                put("id", id)
                put("prayerName", prayerName)
                put("triggerAtMillis", triggerAt)
                put("audioPath", audioPath)
                put("playInSilentMode", silentBypass)
                put("title", title)
                put("body", body)
            }
            jsonArray.put(obj)
            idsArray.put(id)

            scheduleSingleAlarm(
                context = context,
                id = id,
                triggerAt = triggerAt,
                prayerName = prayerName,
                audioPath = audioPath,
                silentBypass = silentBypass,
                title = title,
                body = body
            )
        }

        prefs.edit()
            .putString(KEY_ALARMS, jsonArray.toString())
            .putString(KEY_IDS, idsArray.toString())
            .apply()
    }

    fun rescheduleFromStorage(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS, null) ?: return
        val now = System.currentTimeMillis()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                val triggerAt = obj.optLong("triggerAtMillis", 0L)
                if (triggerAt <= now) continue
                scheduleSingleAlarm(
                    context = context,
                    id = obj.getInt("id"),
                    triggerAt = triggerAt,
                    prayerName = obj.optString("prayerName", "fajr"),
                    audioPath = obj.optString("audioPath", ""),
                    silentBypass = obj.optBoolean("playInSilentMode", true),
                    title = obj.optString("title", ""),
                    body = obj.optString("body", "")
                )
            }
        } catch (_: Exception) {
        }
    }

    private fun cancelExisting(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val rawIds = prefs.getString(KEY_IDS, null) ?: return
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        try {
            val arr = JSONArray(rawIds)
            for (i in 0 until arr.length()) {
                val id = arr.getInt(i)
                val intent = Intent(context, AdhanAlarmReceiver::class.java)
                val pi = PendingIntent.getBroadcast(
                    context,
                    id,
                    intent,
                    PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                )
                if (pi != null) {
                    am.cancel(pi)
                    pi.cancel()
                }
            }
        } catch (_: Exception) {
        }
    }

    private fun scheduleSingleAlarm(
        context: Context,
        id: Int,
        triggerAt: Long,
        prayerName: String,
        audioPath: String,
        silentBypass: Boolean,
        title: String,
        body: String
    ) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            putExtra(AdhanPlaybackService.EXTRA_PRAYER_NAME, prayerName)
            putExtra(AdhanPlaybackService.EXTRA_AUDIO_PATH, audioPath)
            putExtra(AdhanPlaybackService.EXTRA_SILENT_BYPASS, silentBypass)
            putExtra(AdhanPlaybackService.EXTRA_TITLE, title)
            putExtra(AdhanPlaybackService.EXTRA_BODY, body)
        }
        val pi = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val showIntent = Intent(context, MainActivity::class.java)
        val showPi = PendingIntent.getActivity(
            context,
            id + 50000,
            showIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                val info = AlarmManager.AlarmClockInfo(triggerAt, showPi)
                am.setAlarmClock(info, pi)
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        }
    }
}

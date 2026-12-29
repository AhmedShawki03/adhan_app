package com.adhan.offline.simple_adhan

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.os.Bundle

class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "SimpleAdhan::AlarmWakeLock"
        )
        wakeLock.acquire(15_000L)

        try {
            val serviceIntent = Intent(context, AdhanPlaybackService::class.java).apply {
                action = AdhanPlaybackService.ACTION_START_ADHAN
                putExtra(
                    AdhanPlaybackService.EXTRA_PRAYER_NAME,
                    intent.getStringExtra(AdhanPlaybackService.EXTRA_PRAYER_NAME) ?: "fajr"
                )
                putExtra(
                    AdhanPlaybackService.EXTRA_AUDIO_PATH,
                    intent.getStringExtra(AdhanPlaybackService.EXTRA_AUDIO_PATH) ?: ""
                )
                putExtra(
                    AdhanPlaybackService.EXTRA_SILENT_BYPASS,
                    intent.getBooleanExtra(AdhanPlaybackService.EXTRA_SILENT_BYPASS, true)
                )
                putExtra(
                    AdhanPlaybackService.EXTRA_TITLE,
                    intent.getStringExtra(AdhanPlaybackService.EXTRA_TITLE) ?: ""
                )
                putExtra(
                    AdhanPlaybackService.EXTRA_BODY,
                    intent.getStringExtra(AdhanPlaybackService.EXTRA_BODY) ?: ""
                )
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }

            // Launch MainActivity to show on lock screen
            val mainIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            context.startActivity(mainIntent)
        } finally {
            AlarmSchedulerHelper.rescheduleFromConfig(context)
            if (wakeLock.isHeld) {
                wakeLock.release()
            }
        }
    }
}

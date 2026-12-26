package com.adhan.offline.simple_adhan

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import java.io.File

class AdhanPlaybackService : Service() {

    companion object {
        const val CHANNEL_ID = "adhan_alarm_channel_v1"
        const val NOTIFICATION_ID = 7701
        const val ACTION_START_ADHAN = "com.adhan.offline.START_ADHAN"
        const val ACTION_STOP_ADHAN = "com.adhan.offline.STOP_ADHAN"
        const val EXTRA_PRAYER_NAME = "extra_prayer_name"
        const val EXTRA_AUDIO_PATH = "extra_audio_path"
        const val EXTRA_SILENT_BYPASS = "extra_silent_bypass"
        const val EXTRA_TITLE = "extra_title"
        const val EXTRA_BODY = "extra_body"
    }

    private var mediaPlayer: MediaPlayer? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP_ADHAN) {
            stopPlaybackAndService()
            return START_NOT_STICKY
        }

        val prayerName = intent?.getStringExtra(EXTRA_PRAYER_NAME) ?: "fajr"
        val audioPath = intent?.getStringExtra(EXTRA_AUDIO_PATH) ?: ""
        val silentBypass = intent?.getBooleanExtra(EXTRA_SILENT_BYPASS, true) ?: true
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "حان الآن موعد الصلاة"
        val body = intent?.getStringExtra(EXTRA_BODY) ?: ""

        createChannel()

        val fullScreenIntent = Intent(this, MainActivity::class.java).apply {
            action = "com.adhan.offline.SHOW_ADHAN_ALERT"
            addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            )
            putExtra(EXTRA_PRAYER_NAME, prayerName)
        }

        val fullScreenPendingIntent = PendingIntent.getActivity(
            this,
            9001,
            fullScreenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(this, AdhanPlaybackService::class.java).apply {
            action = ACTION_STOP_ADHAN
        }
        val stopPendingIntent = PendingIntent.getService(
            this,
            9002,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(fullScreenPendingIntent)
            .setFullScreenIntent(fullScreenPendingIntent, true)
            .addAction(0, "إغلاق / Stop", stopPendingIntent)
            .build()

        startForeground(NOTIFICATION_ID, notification)

        // Also notify MainActivity directly if already running
        sendBroadcast(Intent("com.adhan.offline.PRAYER_TRIGGERED").apply {
            setPackage(packageName)
            putExtra(EXTRA_PRAYER_NAME, prayerName)
        })

        startAudio(audioPath, silentBypass)
        return START_NOT_STICKY
    }

    private fun startAudio(audioPath: String, silentBypass: Boolean) {
        releasePlayer()
        try {
            val player = MediaPlayer()
            val usage = if (silentBypass) {
                AudioAttributes.USAGE_ALARM
            } else {
                AudioAttributes.USAGE_NOTIFICATION
            }
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(usage)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            val file = File(audioPath)
            if (audioPath.isNotEmpty() && file.exists()) {
                player.setDataSource(file.absolutePath)
            } else {
                val fallbackUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                player.setDataSource(applicationContext, fallbackUri)
            }
            player.setOnCompletionListener {
                stopPlaybackAndService()
            }
            player.setOnErrorListener { _, _, _ ->
                stopPlaybackAndService()
                true
            }
            player.prepare()
            player.start()
            mediaPlayer = player
        } catch (e: Exception) {
            e.printStackTrace()
            stopPlaybackAndService()
        }
    }

    private fun stopPlaybackAndService() {
        releasePlayer()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.cancel(NOTIFICATION_ID)
        stopSelf()
    }

    private fun releasePlayer() {
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.release()
            }
        } catch (_: Exception) {
        }
        mediaPlayer = null
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                CHANNEL_ID,
                "تنبيهات الأذان",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "تشغيل الأذان وشاشة التنبيه وقت الصلاة"
                setBypassDnd(true)
                setSound(null, null)
                lockscreenVisibility = NotificationCompat.VISIBILITY_PUBLIC
            }
            nm.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        releasePlayer()
        super.onDestroy()
    }
}

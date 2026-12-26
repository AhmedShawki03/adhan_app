package com.adhan.offline.simple_adhan

import android.Manifest
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.adhan.offline/alarm"
        private const val REQ_POST_NOTIFICATIONS = 1001
    }

    private var methodChannel: MethodChannel? = null
    private var initialPrayerName: String? = null

    private val prayerTriggerReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val prayer = intent?.getStringExtra(AdhanPlaybackService.EXTRA_PRAYER_NAME)
            if (prayer != null) {
                methodChannel?.invokeMethod("onPrayerTriggered", prayer)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        configureLockScreenFlags()
        initialPrayerName = intent?.getStringExtra(AdhanPlaybackService.EXTRA_PRAYER_NAME)

        val filter = IntentFilter("com.adhan.offline.PRAYER_TRIGGERED")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(prayerTriggerReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(prayerTriggerReceiver, filter)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val prayer = intent.getStringExtra(AdhanPlaybackService.EXTRA_PRAYER_NAME)
        if (prayer != null) {
            initialPrayerName = prayer
            methodChannel?.invokeMethod("onPrayerTriggered", prayer)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarms" -> {
                    @Suppress("UNCHECKED_CAST")
                    val alarms = call.argument<List<Map<String, Any?>>>("alarms") ?: emptyList()
                    @Suppress("UNCHECKED_CAST")
                    val config = call.argument<Map<String, Any?>>("config")
                    if (config != null) {
                        AlarmSchedulerHelper.saveConfig(applicationContext, config)
                    }
                    AlarmSchedulerHelper.saveAndSchedule(applicationContext, alarms)
                    result.success(true)
                }
                "stopActiveAdhan" -> {
                    val stopIntent = Intent(applicationContext, AdhanPlaybackService::class.java).apply {
                        action = AdhanPlaybackService.ACTION_STOP_ADHAN
                    }
                    startService(stopIntent)
                    result.success(true)
                }
                "getInitialTriggeredPrayer" -> {
                    val value = initialPrayerName
                    initialPrayerName = null
                    result.success(value)
                }
                "requestPermissions" -> {
                    requestNotificationPermissionIfNeeded()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun configureLockScreenFlags() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
            val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
            km.requestDismissKeyguard(this, null)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            )
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_POST_NOTIFICATIONS
                )
            }
        }
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(prayerTriggerReceiver)
        } catch (_: Exception) {
        }
        super.onDestroy()
    }
}

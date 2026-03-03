package com.caretrack.caretrack_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.caretrack/alarm"
    private val TAG = "ALARM_TEST"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val triggerTime = call.argument<Long>("triggerTime") ?: 0L
                    val requestCode = call.argument<Int>("requestCode") ?: 0
                    val medicineName = call.argument<String>("medicineName") ?: "Medicine"
                    
                    scheduleAlarm(triggerTime, requestCode, medicineName)
                    result.success(true)
                }
                "cancelAlarm" -> {
                    val requestCode = call.argument<Int>("requestCode") ?: 0
                    cancelAlarm(requestCode)
                    result.success(true)
                }
                "checkPermission" -> {
                    val canSchedule = checkExactAlarmPermission()
                    result.success(canSchedule)
                }
                "requestPermission" -> {
                    requestExactAlarmPermission()
                    result.success(true)
                }
                "checkBatteryOptimization" -> {
                    result.success(isIgnoringBatteryOptimizations())
                }
                "requestBatteryOptimization" -> {
                    requestBatteryOptimization()
                    result.success(true)
                }
                "getAlarmAction" -> {
                    val requestCode = call.argument<Int>("requestCode") ?: 0
                    val action = getAlarmAction(requestCode)
                    result.success(action)
                }
                "clearAlarmAction" -> {
                    val requestCode = call.argument<Int>("requestCode") ?: 0
                    clearAlarmAction(requestCode)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
    
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Start foreground service to keep alarms working
        startAlarmService()
    }
    
    private fun startAlarmService() {
        try {
            val serviceIntent = Intent(this, AlarmService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
            Log.d(TAG, "Started AlarmService")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to start AlarmService: $e")
        }
    }
    
    private fun scheduleAlarm(triggerTime: Long, requestCode: Int, medicineName: String) {
        AlarmScheduler.scheduleAlarm(this, triggerTime, requestCode, medicineName)
    }
    
    private fun cancelAlarm(requestCode: Int) {
        AlarmScheduler.cancelAlarm(this, requestCode)
    }
    
    private fun checkExactAlarmPermission(): Boolean {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }
    }
    
    private fun requestExactAlarmPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
            } catch (e: Exception) {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
                startActivity(intent)
            }
        }
    }
    
    private fun isIgnoringBatteryOptimizations(): Boolean {
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        return powerManager.isIgnoringBatteryOptimizations(packageName)
    }
    
    private fun requestBatteryOptimization() {
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        } catch (e: Exception) {
            // Some devices don't support this
        }
    }
    
    private fun getAlarmAction(requestCode: Int): String? {
        val prefs = getSharedPreferences("alarm_actions", Context.MODE_PRIVATE)
        return prefs.getString("action_$requestCode", null)
    }
    
    private fun clearAlarmAction(requestCode: Int) {
        val prefs = getSharedPreferences("alarm_actions", Context.MODE_PRIVATE)
        prefs.edit().remove("action_$requestCode").apply()
    }
}

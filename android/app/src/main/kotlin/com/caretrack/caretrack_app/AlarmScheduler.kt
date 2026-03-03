package com.caretrack.caretrack_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

object AlarmScheduler {
    private val TAG = "ALARM_TEST"
    private const val CHANNEL_ID = "com.caretrack.alarm"
    
    fun scheduleAlarm(context: Context, triggerTimeMillis: Long, requestCode: Int, medicineName: String) {
        Log.d(TAG, "AlarmScheduler.scheduleAlarm called for $medicineName at $triggerTimeMillis")
        
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("medicine_name", medicineName)
            putExtra("request_code", requestCode)
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        // Cancel existing first
        alarmManager.cancel(pendingIntent)
        
        // Use setAlarmClock for most reliable alarm (shows in status bar)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (alarmManager.canScheduleExactAlarms()) {
                Log.d(TAG, "Using setAlarmClock for API 31+")
                // Use setAlarmClock - most reliable, shows in status bar
                val alarmClockInfo = AlarmManager.AlarmClockInfo(
                    triggerTimeMillis,
                    pendingIntent
                )
                alarmManager.setAlarmClock(alarmClockInfo, pendingIntent)
            } else {
                Log.w(TAG, "Cannot schedule exact alarms - using fallback")
                // Fallback to inexact alarm
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerTimeMillis,
                    pendingIntent
                )
            }
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Log.d(TAG, "Using setExactAndAllowWhileIdle for API 23+")
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerTimeMillis,
                pendingIntent
            )
        } else {
            Log.d(TAG, "Using setExact for older API")
            alarmManager.setExact(
                AlarmManager.RTC_WAKEUP,
                triggerTimeMillis,
                pendingIntent
            )
        }
        
        Log.d(TAG, "Alarm scheduled successfully for $medicineName")
        
        // Store alarm info for boot receiver
        val prefs = context.getSharedPreferences("scheduled_alarms", Context.MODE_PRIVATE)
        val existingIds = prefs.getStringSet("alarm_ids", emptySet())?.toMutableSet() ?: mutableSetOf()
        existingIds.add(requestCode.toString())
        prefs.edit().putStringSet("alarm_ids", existingIds)
            .putLong("trigger_$requestCode", triggerTimeMillis)
            .putString("medicine_$requestCode", medicineName)
            .putInt("requestCode_$requestCode", requestCode)
            .apply()
    }
    
    fun cancelAlarm(context: Context, requestCode: Int) {
        Log.d(TAG, "AlarmScheduler.cancelAlarm called for requestCode $requestCode")
        
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)
        
        Log.d(TAG, "Alarm cancelled for requestCode $requestCode")
        
        // Remove alarm info from SharedPreferences
        val prefs = context.getSharedPreferences("scheduled_alarms", Context.MODE_PRIVATE)
        val alarmIds = prefs.getStringSet("alarm_ids", emptySet())?.toMutableSet() ?: mutableSetOf()
        alarmIds.remove(requestCode.toString())
        prefs.edit().putStringSet("alarm_ids", alarmIds)
            .remove("trigger_$requestCode")
            .remove("medicine_$requestCode")
            .remove("requestCode_$requestCode")
            .apply()
    }
}

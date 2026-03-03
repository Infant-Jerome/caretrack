package com.caretrack.caretrack_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            // Read scheduled alarms from SharedPreferences and reschedule
            val prefs = context.getSharedPreferences("scheduled_alarms", Context.MODE_PRIVATE)
            val alarmIds = prefs.getStringSet("alarm_ids", emptySet()) ?: emptySet()
            
            for (id in alarmIds) {
                val medicineName = prefs.getString("medicine_$id", "Medicine") ?: "Medicine"
                val triggerTime = prefs.getLong("trigger_$id", 0L)
                val requestCode = prefs.getInt("requestCode_$id", id.hashCode())
                
                if (triggerTime > System.currentTimeMillis()) {
                    AlarmScheduler.scheduleAlarm(context, triggerTime, requestCode, medicineName)
                }
            }
        }
    }
}

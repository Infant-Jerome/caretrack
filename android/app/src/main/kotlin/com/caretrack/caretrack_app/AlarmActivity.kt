package com.caretrack.caretrack_app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log
import android.view.WindowManager

class AlarmActivity : Activity() {
    private val TAG = "ALARM_TEST"
    private var mediaPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null
    private var medicineName: String = ""
    private var requestCode: Int = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        Log.d(TAG, "AlarmActivity onCreate called!")
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD
            )
        }
        
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        
        medicineName = intent.getStringExtra("medicine_name") ?: "Medicine"
        requestCode = intent.getIntExtra("request_code", 0)
        
        Log.d(TAG, "Showing alarm for: $medicineName")
        
        setContentView(R.layout.alarm_activity)
        
        // Display medicine name
        findViewById<android.widget.TextView>(R.id.tv_medicine_name).text = medicineName
        
        // Start sound
        startAlarmSound()
        
        // Start vibration
        startVibration()
        
        // Setup buttons
        setupButtons()
    }
    
    private fun startAlarmSound() {
        try {
            Log.d(TAG, "Starting alarm sound")
            val alarmUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            mediaPlayer = MediaPlayer().apply {
                setDataSource(this@AlarmActivity, alarmUri)
                isLooping = true
                prepare()
                start()
            }
            Log.d(TAG, "Alarm sound started")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to start alarm sound: $e")
            e.printStackTrace()
        }
    }
    
    private fun startVibration() {
        vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vibratorManager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            vibratorManager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 500, 500), 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(longArrayOf(0, 500, 500), 0)
        }
        Log.d(TAG, "Vibration started")
    }
    
    private fun setupButtons() {
        Log.d(TAG, "Setting up buttons")
        findViewById<android.widget.Button>(R.id.btn_take).setOnClickListener {
            onTakeClicked()
        }
        
        findViewById<android.widget.Button>(R.id.btn_snooze).setOnClickListener {
            onSnoozeClicked()
        }
        
        findViewById<android.widget.Button>(R.id.btn_skip).setOnClickListener {
            onSkipClicked()
        }
    }
    
    private fun onTakeClicked() {
        Log.d(TAG, "Take button clicked")
        stopAlarm()
        AlarmScheduler.cancelAlarm(this, requestCode)
        notifyFlutter("taken")
        finish()
    }
    
    private fun onSnoozeClicked() {
        Log.d(TAG, "Snooze button clicked")
        stopAlarm()
        
        // Snooze for 10 minutes
        val snoozeTime = System.currentTimeMillis() + (10 * 60 * 1000)
        AlarmScheduler.scheduleAlarm(this, snoozeTime, requestCode, medicineName)
        
        finish()
    }
    
    private fun onSkipClicked() {
        Log.d(TAG, "Skip button clicked")
        stopAlarm()
        AlarmScheduler.cancelAlarm(this, requestCode)
        notifyFlutter("missed")
        finish()
    }
    
    private fun stopAlarm() {
        Log.d(TAG, "Stopping alarm")
        mediaPlayer?.apply {
            if (isPlaying) stop()
            release()
        }
        mediaPlayer = null
        
        vibrator?.cancel()
    }
    
    private fun notifyFlutter(action: String) {
        val prefs = getSharedPreferences("alarm_actions", Context.MODE_PRIVATE)
        prefs.edit().putString("action_$requestCode", action).apply()
    }
    
    override fun onDestroy() {
        stopAlarm()
        super.onDestroy()
    }
}

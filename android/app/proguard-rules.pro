# ProGuard rules for CareTrack+

# Keep AlarmReceiver, AlarmActivity, BootReceiver
-keep class com.caretrack.caretrack_app.AlarmReceiver { *; }
-keep class com.caretrack.caretrack_app.AlarmActivity { *; }
-keep class com.caretrack.caretrack_app.BootReceiver { *; }
-keep class com.caretrack.caretrack_app.AlarmScheduler { *; }
-keep class com.caretrack.caretrack_app.AlarmService { *; }

# Keep method channel
-keep class com.caretrack.caretrack_app.MainActivity { *; }

# Flutter specific
-keep class io.flutter.** { *; }
-keep class androidx.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Google Play Core
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

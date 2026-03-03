import 'package:flutter/services.dart';

class AlarmService {
  static const MethodChannel _channel = MethodChannel('com.caretrack/alarm');
  
  /// Initialize alarm service - call on app start
  static Future<void> initialize() async {
    // Check exact alarm permission
    final hasPermission = await checkPermission();
    if (!hasPermission) {
      await requestPermission();
    }
    
    // Check battery optimization
    final batteryOk = await checkBatteryOptimization();
    if (!batteryOk) {
      await requestBatteryOptimization();
    }
  }
  
  /// Schedule an exact alarm for medicine reminder
  static Future<bool> scheduleAlarm({
    required int requestCode,
    required String medicineName,
    required DateTime scheduledTime,
  }) async {
    try {
      final triggerTime = scheduledTime.millisecondsSinceEpoch;
      final result = await _channel.invokeMethod<bool>('scheduleAlarm', {
        'triggerTime': triggerTime,
        'requestCode': requestCode,
        'medicineName': medicineName,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to schedule alarm: ${e.message}');
      return false;
    }
  }
  
  /// Cancel a scheduled alarm
  static Future<bool> cancelAlarm(int requestCode) async {
    try {
      final result = await _channel.invokeMethod<bool>('cancelAlarm', {
        'requestCode': requestCode,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to cancel alarm: ${e.message}');
      return false;
    }
  }
  
  /// Check if exact alarm permission is granted
  static Future<bool> checkPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to check permission: ${e.message}');
      return false;
    }
  }
  
  /// Request exact alarm permission
  static Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to request permission: ${e.message}');
      return false;
    }
  }
  
  /// Generate unique request code from medicine ID
  static int getRequestCode(String medicineId) {
    return medicineId.hashCode;
  }
  
  /// Check if battery optimization is disabled
  static Future<bool> checkBatteryOptimization() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkBatteryOptimization');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to check battery optimization: ${e.message}');
      return false;
    }
  }
  
  /// Request to disable battery optimization
  static Future<bool> requestBatteryOptimization() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestBatteryOptimization');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to request battery optimization: ${e.message}');
      return false;
    }
  }
  
  /// Get alarm action (taken/missed) for a specific requestCode
  static Future<String?> getAlarmAction(int requestCode) async {
    try {
      final result = await _channel.invokeMethod<String>('getAlarmAction', {
        'requestCode': requestCode,
      });
      return result;
    } on PlatformException catch (e) {
      print('Failed to get alarm action: ${e.message}');
      return null;
    }
  }
  
  /// Clear alarm action after processing
  static Future<bool> clearAlarmAction(int requestCode) async {
    try {
      final result = await _channel.invokeMethod<bool>('clearAlarmAction', {
        'requestCode': requestCode,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to clear alarm action: ${e.message}');
      return false;
    }
  }
  
  /// Process pending alarm actions for a list of medicine IDs
  /// Returns list of medicine IDs that were marked as missed
  static Future<List<String>> processPendingAlarmActions(List<String> medicineIds) async {
    final List<String> missedMedicines = [];
    
    for (final medicineId in medicineIds) {
      final requestCode = getRequestCode(medicineId);
      final action = await getAlarmAction(requestCode);
      
      if (action == 'missed') {
        missedMedicines.add(medicineId);
        // Clear the action after reading
        await clearAlarmAction(requestCode);
      } else if (action == 'taken') {
        // Just clear the action - health score doesn't change on taken
        await clearAlarmAction(requestCode);
      }
    }
    
    return missedMedicines;
  }
}

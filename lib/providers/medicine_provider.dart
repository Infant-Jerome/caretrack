import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/medicine.dart';
import '../data/models/user_stats.dart';
import '../data/repositories/medicine_repository.dart';
import '../services/alarm_service.dart';

class MedicineProvider extends ChangeNotifier {
  final MedicineRepository _repository = MedicineRepository();
  final Uuid _uuid = const Uuid();
  
  List<MedicineModel> _medicines = [];
  UserStatsModel? _userStats;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  
  StreamSubscription<List<MedicineModel>>? _medicinesSubscription;

  // Getters
  List<MedicineModel> get medicines => _medicines;
  UserStatsModel? get userStats => _userStats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  MedicineRepository get repository => _repository;

  /// Calculate health score based on medicines
  int get calculatedHealthScore {
    if (_medicines.isEmpty) return 0;
    if (_userStats == null) return 100;
    
    final totalMissed = _userStats!.totalMissed;
    if (totalMissed == 0) {
      return 100;
    }
    return (100 - (totalMissed * 2)).clamp(0, 100);
  }

  /// Initialize with user ID
  Future<void> initialize(String userId) async {
    if (_isInitialized) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.initialize(userId);
      
      _medicinesSubscription = _repository.medicinesStream.listen((medicines) {
        _medicines = medicines;
        notifyListeners();
      });

      _medicines = await _repository.getMedicines();
      _userStats = await _repository.getUserStats();
      if (_userStats == null) {
        if (_medicines.isNotEmpty) {
          _userStats = UserStatsModel(
            healthStability: 100,
            totalMissed: 0,
            totalTaken: 0,
            updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
          );
        } else {
          _userStats = UserStatsModel.initial();
        }
        await _repository.updateUserStats(_userStats!);
      }
      
      // Process any pending alarm actions from when app was closed
      await _processPendingAlarmActions();
      
      _isInitialized = true;
      
      _isInitialized = true;
      _error = null;
    } catch (e) {
      _error = 'Failed to initialize: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new medicine
  Future<bool> addMedicine({
    required String name,
    required String dosage,
    required String scheduleTime,
    required int timeMillis,
    required bool reminderEnabled,
    required MedicineFrequency frequency,
  }) async {
    _error = null;
    
    try {
      final medicine = MedicineModel(
        id: _uuid.v4(),
        name: name,
        dosage: dosage,
        scheduleTime: scheduleTime,
        reminderEnabled: reminderEnabled,
        frequency: frequency,
        taken: false,
        timeMillis: timeMillis,
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        isActive: true,
        isSynced: false,
      );

      _repository.createMedicine(medicine);
      
      if (_medicines.isEmpty) {
        _userStats = UserStatsModel(
          healthStability: 100,
          totalMissed: 0,
          totalTaken: 0,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        );
        _repository.updateUserStats(_userStats!);
      }
      
      // Schedule alarm if reminder enabled
      if (reminderEnabled) {
        _scheduleAlarm(medicine);
      }
      
      return true;
    } catch (e) {
      _error = 'Failed to add medicine: $e';
      notifyListeners();
      return false;
    }
  }

  /// Schedule alarm for medicine
  Future<void> _scheduleAlarm(MedicineModel medicine) async {
    // Check battery optimization first - important for alarms to work
    final batteryOk = await AlarmService.checkBatteryOptimization();
    if (!batteryOk) {
      await AlarmService.requestBatteryOptimization();
    }
    
    // Check and request exact alarm permission
    final hasPermission = await AlarmService.checkPermission();
    if (!hasPermission) {
      await AlarmService.requestPermission();
      // Check again after user responds
      final stillHasPermission = await AlarmService.checkPermission();
      if (!stillHasPermission) {
        print('Exact alarm permission not granted');
        return;
      }
    }
    
    final now = DateTime.now();
    final scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      medicine.timeMillis ~/ 3600000,
      (medicine.timeMillis % 3600000) ~/ 60000,
    );
    
    var alarmTime = scheduledTime;
    if (scheduledTime.isBefore(now)) {
      alarmTime = scheduledTime.add(const Duration(days: 1));
    }
    
    final requestCode = AlarmService.getRequestCode(medicine.id);
    final success = await AlarmService.scheduleAlarm(
      requestCode: requestCode,
      medicineName: medicine.name,
      scheduledTime: alarmTime,
    );
    
    if (!success) {
      print('Failed to schedule alarm for ${medicine.name}');
    } else {
      print('Alarm scheduled successfully for ${medicine.name} at $alarmTime');
    }
  }

  /// Update an existing medicine
  Future<bool> updateMedicine(MedicineModel medicine) async {
    _error = null;
    
    try {
      await _repository.updateMedicine(medicine);
      return true;
    } catch (e) {
      _error = 'Failed to update medicine: $e';
      notifyListeners();
      return false;
    }
  }

  /// Delete a medicine
  Future<bool> deleteMedicine(String id) async {
    _error = null;
    
    try {
      await _repository.deleteMedicine(id);
      // Cancel alarm when deleted
      final requestCode = AlarmService.getRequestCode(id);
      AlarmService.cancelAlarm(requestCode);
      return true;
    } catch (e) {
      _error = 'Failed to delete medicine: $e';
      notifyListeners();
      return false;
    }
  }

  /// Mark medicine as taken
  Future<void> markAsTaken(String id) async {
    final medicine = _medicines.firstWhere((m) => m.id == id);
    final updated = medicine.copyWith(taken: true);
    
    await updateMedicine(updated);
    
    if (_userStats != null) {
      _userStats = _userStats!.copyWith(
        totalTaken: _userStats!.totalTaken + 1,
        healthStability: calculatedHealthScore,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
      );
      await _repository.updateUserStats(_userStats!);
      notifyListeners();
    }
  }

  /// Mark medicine as missed
  Future<void> markAsMissed(String id) async {
    final medicine = _medicines.firstWhere((m) => m.id == id);
    final updated = medicine.copyWith(taken: false);
    
    await updateMedicine(updated);
    
    if (_userStats != null) {
      _userStats = _userStats!.copyWith(
        totalMissed: _userStats!.totalMissed + 1,
        healthStability: calculatedHealthScore,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
      );
      await _repository.updateUserStats(_userStats!);
      notifyListeners();
    }
  }
  
  /// Process pending alarm actions from Android when app was closed
  Future<void> _processPendingAlarmActions() async {
    if (_medicines.isEmpty) return;
    
    try {
      // Get all medicine IDs
      final medicineIds = _medicines.map((m) => m.id).toList();
      
      // Check for pending alarm actions
      final missedIds = await AlarmService.processPendingAlarmActions(medicineIds);
      
      // Mark each missed medicine
      for (final medicineId in missedIds) {
        await markAsMissed(medicineId);
      }
      
      if (missedIds.isNotEmpty) {
        print('Processed ${missedIds.length} missed medicine alarms');
      }
    } catch (e) {
      print('Failed to process pending alarm actions: $e');
    }
  }
  
  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Logout - clear local data
  Future<void> logout() async {
    await _medicinesSubscription?.cancel();
    await _repository.clearLocalData();
    _medicines = [];
    _userStats = null;
    _isInitialized = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _medicinesSubscription?.cancel();
    _repository.dispose();
    super.dispose();
  }
}

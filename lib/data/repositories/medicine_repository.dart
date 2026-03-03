import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';
import '../models/user_stats.dart';

class MedicineRepository {
  static const String _boxName = 'medicines';
  static const String _statsBoxName = 'user_stats';
  static const String _statsDocId = 'stats';

  Box<MedicineModel>? _box;
  Box<UserStatsModel>? _statsBox;
  
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Stream controller for reactive updates
  final StreamController<List<MedicineModel>> _medicinesStreamController = 
      StreamController<List<MedicineModel>>.broadcast();

  // Current user ID (set after login)
  String? _currentUserId;

  // Getters
  Box<MedicineModel> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Medicine box not initialized. Call initialize() first.');
    }
    return _box!;
  }

  Stream<List<MedicineModel>> get medicinesStream => _medicinesStreamController.stream;

  /// Initialize the repository with user ID
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    _box = await Hive.openBox<MedicineModel>('${_boxName}_$userId');
    _statsBox = await Hive.openBox<UserStatsModel>('${_statsBoxName}_$userId');
    
    // Listen to Hive changes
    _box!.listenable().addListener(_onHiveChanged);
    
    // Emit initial data
    _emitMedicines();
  }

  /// Handle Hive changes
  void _onHiveChanged() {
    _emitMedicines();
  }

  /// Emit medicines to stream
  void _emitMedicines() {
    if (_box != null && _box!.isOpen) {
      final medicines = _box!.values.where((m) => m.isActive).toList();
      medicines.sort((a, b) => a.timeMillis.compareTo(b.timeMillis));
      _medicinesStreamController.add(medicines);
    }
  }

  /// Get all active medicines from local storage
  Future<List<MedicineModel>> getMedicines() async {
    if (_box == null || !_box!.isOpen) {
      return [];
    }
    final medicines = _box!.values.where((m) => m.isActive).toList();
    medicines.sort((a, b) => a.timeMillis.compareTo(b.timeMillis));
    return medicines;
  }

  /// Get medicine by ID
  Future<MedicineModel?> getMedicineById(String id) async {
    if (_box == null || !_box!.isOpen) {
      return null;
    }
    return _box!.get(id);
  }

  /// Create a new medicine - INSTANT local save + emit, then background sync
  Future<void> createMedicine(MedicineModel medicine) async {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Medicine box not initialized');
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final newMedicine = medicine.copyWith(
      createdAtMillis: now,
      updatedAtMillis: now,
      isActive: true,
      isSynced: false,
    );

    // Save to Hive immediately
    await _box!.put(newMedicine.id, newMedicine);
    
    // EMIT IMMEDIATELY - UI updates instantly!
    _emitMedicines();
    
    // Background sync - don't await!
    _syncMedicineToCloud(newMedicine);
  }

  /// Update an existing medicine - INSTANT emit
  Future<void> updateMedicine(MedicineModel medicine) async {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Medicine box not initialized');
    }

    final updatedMedicine = medicine.copyWith(
      updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
      isSynced: false,
    );

    // Update in Hive immediately
    await _box!.put(updatedMedicine.id, updatedMedicine);
    
    // EMIT IMMEDIATELY - UI updates instantly!
    _emitMedicines();
    
    // Background sync - don't await!
    _syncMedicineToCloud(updatedMedicine);
  }

  /// Delete a medicine (soft delete) - INSTANT emit
  Future<void> deleteMedicine(String id) async {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Medicine box not initialized');
    }

    final existing = _box!.get(id);
    if (existing != null) {
      // Soft delete - mark as inactive
      final deletedMedicine = existing.copyWith(
        isActive: false,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        isSynced: false,
      );
      
      await _box!.put(id, deletedMedicine);
      
      // EMIT IMMEDIATELY - UI updates instantly!
      _emitMedicines();
      
      // Background delete - don't await!
      _deleteMedicineFromCloud(id);
    }
  }

  /// Permanently delete from local storage
  Future<void> permanentlyDelete(String id) async {
    if (_box == null || !_box!.isOpen) {
      return;
    }
    await _box!.delete(id);
    _emitMedicines();
  }

  /// Sync medicine to Firestore
  Future<void> _syncMedicineToCloud(MedicineModel medicine) async {
    if (_currentUserId == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('medicines')
          .doc(medicine.id)
          .set(medicine.toFirestore(), SetOptions(merge: true));

      // Mark as synced
      if (_box != null && _box!.isOpen) {
        final synced = medicine.copyWith(isSynced: true);
        await _box!.put(medicine.id, synced);
      }
    } catch (e) {
      // Keep locally - will retry later
      print('Failed to sync medicine to cloud: $e');
    }
  }

  /// Delete medicine from Firestore
  Future<void> _deleteMedicineFromCloud(String medicineId) async {
    if (_currentUserId == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('medicines')
          .doc(medicineId)
          .delete();
    } catch (e) {
      print('Failed to delete medicine from cloud: $e');
    }
  }

  /// Sync medicines from cloud to local
  Future<void> syncFromCloud() async {
    if (_currentUserId == null || _box == null || !_box!.isOpen) {
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('medicines')
          .get();

      for (final doc in snapshot.docs) {
        final cloudMedicine = MedicineModel.fromFirestore(doc.data());
        final localMedicine = _box!.get(cloudMedicine.id);

        if (localMedicine == null) {
          // New medicine from cloud - add locally
          await _box!.put(cloudMedicine.id, cloudMedicine);
        } else if (cloudMedicine.updatedAtMillis > localMedicine.updatedAtMillis) {
          // Cloud is newer - update locally
          await _box!.put(cloudMedicine.id, cloudMedicine);
        }
        // If local is newer, keep local (conflict resolution)
      }

      _emitMedicines();
    } catch (e) {
      print('Failed to sync from cloud: $e');
    }
  }

  /// Sync all local medicines to cloud
  Future<void> syncToCloud() async {
    if (_currentUserId == null || _box == null || !_box!.isOpen) {
      return;
    }

    final medicines = _box!.values.where((m) => m.isActive && !m.isSynced).toList();

    for (final medicine in medicines) {
      await _syncMedicineToCloud(medicine);
    }
  }

  /// Get user stats
  Future<UserStatsModel?> getUserStats() async {
    if (_statsBox == null || !_statsBox!.isOpen) {
      return null;
    }
    return _statsBox!.get(_statsDocId);
  }

  /// Update user stats
  Future<void> updateUserStats(UserStatsModel stats) async {
    if (_statsBox == null || !_statsBox!.isOpen) {
      throw Exception('Stats box not initialized');
    }

    await _statsBox!.put(_statsDocId, stats);
    
    // Sync to Firestore
    await _syncStatsToCloud(stats);
  }

  /// Sync stats to Firestore
  Future<void> _syncStatsToCloud(UserStatsModel stats) async {
    if (_currentUserId == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('stats')
          .doc(_statsDocId)
          .set(stats.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      print('Failed to sync stats to cloud: $e');
    }
  }

  /// Fetch stats from Firestore
  Future<UserStatsModel?> fetchStatsFromCloud() async {
    if (_currentUserId == null) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('stats')
          .doc(_statsDocId)
          .get();

      if (doc.exists) {
        final stats = UserStatsModel.fromFirestore(doc.data()!);
        
        // Save locally
        if (_statsBox != null && _statsBox!.isOpen) {
          await _statsBox!.put(_statsDocId, stats);
        }
        
        return stats;
      }
    } catch (e) {
      print('Failed to fetch stats from cloud: $e');
    }
    
    return null;
  }

  /// Check if local storage is empty (for reinstall recovery)
  Future<bool> isLocalStorageEmpty() async {
    if (_box == null || !_box!.isOpen) {
      return true;
    }
    return _box!.isEmpty;
  }

  /// Clear all local data (for logout)
  Future<void> clearLocalData() async {
    if (_box != null && _box!.isOpen) {
      await _box!.clear();
    }
    if (_statsBox != null && _statsBox!.isOpen) {
      await _statsBox!.clear();
    }
    _emitMedicines();
  }

  /// Dispose resources
  Future<void> dispose() async {
    if (_box != null && _box!.isOpen) {
      _box!.listenable().removeListener(_onHiveChanged);
    }
    await _medicinesStreamController.close();
  }
}

import 'package:flutter/foundation.dart';

import '../../domain/entities/medicine_entity.dart';
import '../../domain/usecases/add_medicine_usecase.dart';
import '../../domain/usecases/delete_medicine_usecase.dart';
import '../../domain/usecases/get_all_medicines_usecase.dart';
import '../../domain/usecases/update_medicine_usecase.dart';

class MedicineProvider extends ChangeNotifier {
  final GetAllMedicinesUseCase _getAllMedicines;
  final AddMedicineUseCase _addMedicine;
  final UpdateMedicineUseCase _updateMedicine;
  final DeleteMedicineUseCase _deleteMedicine;
  List<MedicineEntity> _medicines = const [];

  MedicineProvider(
    this._getAllMedicines,
    this._addMedicine,
    this._updateMedicine,
    this._deleteMedicine,
  ) {
    load();
  }

  List<MedicineEntity> get medicines => List.unmodifiable(_medicines);

  /// Medicines sorted by reminder time.
  List<MedicineEntity> get sortedByTime =>
      [..._medicines]..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));

  List<MedicineEntity> get pending =>
      sortedByTime.where((medicine) => !medicine.isTaken).toList();

  List<MedicineEntity> get taken =>
      sortedByTime.where((medicine) => medicine.isTaken).toList();

  List<MedicineEntity> get needingRefill =>
      _medicines.where((medicine) => medicine.needsRefill).toList();

  MedicineEntity? byId(String id) {
    for (final medicine in _medicines) {
      if (medicine.id == id) return medicine;
    }
    return null;
  }

  bool isBusy = false;
  String? error;

  Future<void> load() => _run(() async {});

  /// Runs one server operation, then reloads. Returns false on failure.
  Future<bool> _run(Future<void> Function() operation) async {
    isBusy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
      _medicines = await _getAllMedicines();
    } catch (e) {
      debugPrint('Server request failed: $e');
      error = 'Cannot reach the server. Your change may not be saved.';
    }
    isBusy = false;
    notifyListeners();
    return error == null;
  }

  Future<bool> addMedicine(MedicineEntity medicine) =>
      _run(() => _addMedicine(medicine));

  Future<bool> updateMedicine(MedicineEntity medicine) =>
      _run(() => _updateMedicine(medicine));

  Future<bool> deleteMedicine(String id) => _run(() => _deleteMedicine(id));

  /// Marks a medicine as taken (or undoes it) and reduces stock by one.
  void setTaken(String id, bool taken) {
    final medicine = byId(id);
    if (medicine == null || medicine.isTaken == taken) return;
    final newStock = taken
        ? (medicine.stock > 0 ? medicine.stock - 1 : 0)
        : medicine.stock + 1;
    updateMedicine(medicine.copyWith(isTaken: taken, stock: newStock));
  }

  void refill(String id, {int amount = 30}) {
    final medicine = byId(id);
    if (medicine == null) return;
    updateMedicine(medicine.copyWith(stock: amount));
  }
}

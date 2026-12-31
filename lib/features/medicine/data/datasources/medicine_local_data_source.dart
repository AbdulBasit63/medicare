import '../../domain/entities/medicine_entity.dart';

abstract interface class MedicineLocalDataSource {
  Future<List<MedicineEntity>> getAll();

  Future<void> add(MedicineEntity medicine);

  Future<void> update(MedicineEntity medicine);

  Future<void> delete(String id);
}

/// In-memory version used by the widget tests.
class InMemoryMedicineLocalDataSource implements MedicineLocalDataSource {
  final List<MedicineEntity> _medicines = [];
  int _nextId = 1;

  @override
  Future<List<MedicineEntity>> getAll() async => List.unmodifiable(_medicines);

  @override
  Future<void> add(MedicineEntity medicine) async {
    _medicines.add(medicine.copyWith(id: 'med_${_nextId++}'));
  }

  @override
  Future<void> update(MedicineEntity medicine) async {
    final index = _medicines.indexWhere((item) => item.id == medicine.id);
    if (index != -1) _medicines[index] = medicine;
  }

  @override
  Future<void> delete(String id) async =>
      _medicines.removeWhere((item) => item.id == id);
}

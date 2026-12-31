import '../entities/medicine_entity.dart';

abstract interface class MedicineRepository {
  Future<List<MedicineEntity>> getAll();

  Future<void> add(MedicineEntity medicine);

  Future<void> update(MedicineEntity medicine);

  Future<void> delete(String id);
}

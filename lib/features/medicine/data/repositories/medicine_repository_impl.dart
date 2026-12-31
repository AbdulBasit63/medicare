import '../../domain/entities/medicine_entity.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../datasources/medicine_local_data_source.dart';

class MedicineRepositoryImpl implements MedicineRepository {
  final MedicineLocalDataSource _localDataSource;

  const MedicineRepositoryImpl(this._localDataSource);

  @override
  Future<List<MedicineEntity>> getAll() => _localDataSource.getAll();

  @override
  Future<void> add(MedicineEntity medicine) => _localDataSource.add(medicine);

  @override
  Future<void> update(MedicineEntity medicine) =>
      _localDataSource.update(medicine);

  @override
  Future<void> delete(String id) => _localDataSource.delete(id);
}

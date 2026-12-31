import '../entities/medicine_entity.dart';
import '../repositories/medicine_repository.dart';

class UpdateMedicineUseCase {
  final MedicineRepository _repository;

  const UpdateMedicineUseCase(this._repository);

  Future<void> call(MedicineEntity medicine) => _repository.update(medicine);
}

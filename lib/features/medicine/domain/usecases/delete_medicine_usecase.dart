import '../repositories/medicine_repository.dart';

class DeleteMedicineUseCase {
  final MedicineRepository _repository;

  const DeleteMedicineUseCase(this._repository);

  Future<void> call(String id) => _repository.delete(id);
}

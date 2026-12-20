import 'package:injectable/injectable.dart';
import '../entities/kids/kid_child.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class UpdateKidCareUseCase {
  final KidsCheckinRepository _repository;
  const UpdateKidCareUseCase(this._repository);

  Future<KidsFamily> call(int memberId, int childId, {String? allergies, String? medicalNotes}) =>
      _repository.updateCare(memberId, childId, allergies: allergies, medicalNotes: medicalNotes);
}

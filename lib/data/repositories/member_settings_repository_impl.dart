import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_settings.dart';
import '../../domain/repositories/member_settings_repository.dart';
import '../sources/remote/member_settings_remote_data_source.dart';

@LazySingleton(as: MemberSettingsRepository)
class MemberSettingsRepositoryImpl implements MemberSettingsRepository {
  final MemberSettingsRemoteDataSource _remote;
  const MemberSettingsRepositoryImpl(this._remote);

  Future<T> _guard<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    }
  }

  @override
  Future<MemberFullProfile> getProfile({required int memberId}) =>
      _guard(() => _remote.getProfile(memberId: memberId));

  @override
  Future<MemberFullProfile> updateProfile({
    required int memberId,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? birthDate,
    String? gender,
    String? maritalStatus,
    String? emergencyContact,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) => _guard(
        () => _remote.updateProfile(
          memberId: memberId,
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          address: address,
          birthDate: birthDate,
          gender: gender,
          maritalStatus: maritalStatus,
          emergencyContact: emergencyContact,
          emergencyContactPhone: emergencyContactPhone,
          emergencyContactRelationship: emergencyContactRelationship,
        ),
      );

  @override
  Future<MemberPreferences> updatePreferences({
    required int memberId,
    required MemberPreferences preferences,
  }) => _guard(
        () => _remote.updatePreferences(
          memberId: memberId,
          preferences: preferences,
        ),
      );

  @override
  Future<MemberFamily> addFamilyMember({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  }) => _guard(
        () => _remote.addFamilyMember(
          memberId: memberId,
          targetDocumentNumber: targetDocumentNumber,
          relationship: relationship,
        ),
      );

  @override
  Future<void> removeFamilyMember({
    required int familyMemberId,
    required int memberId,
  }) => _guard(
        () => _remote.removeFamilyMember(
          familyMemberId: familyMemberId,
          memberId: memberId,
        ),
      );
}

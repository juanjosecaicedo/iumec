import '../entities/member_contact_field.dart';
import '../entities/member_profile_changes.dart';
import '../entities/member_settings.dart';

abstract class MemberSettingsRepository {
  Future<MemberFullProfile> getProfile({required int memberId});

  Future<MemberFullProfile> updateProfile({
    required int memberId,
    required MemberProfileChanges changes,
  });

  /// Sends a confirmation code and returns the id of the pending change.
  Future<String> requestContactChange({
    required MemberContactField field,
    required String value,
  });

  Future<MemberFullProfile> confirmContactChange({
    required String changeId,
    required String code,
  });

  Future<MemberPreferences> updatePreferences({
    required int memberId,
    required MemberPreferences preferences,
  });

  Future<MemberFamily> addFamilyMember({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  });

  Future<void> removeFamilyMember({
    required int familyMemberId,
    required int memberId,
  });
}

import '../../domain/entities/member_profile.dart';

class MemberProfileModel extends MemberProfile {
  const MemberProfileModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.fullName,
    required super.documentNumber,
    super.email,
    super.phone,
    super.documentType,
    super.churchId,
  });

  factory MemberProfileModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    return MemberProfileModel(
      id: (data['id'] as num).toInt(),
      firstName: data['first_name'] as String? ?? '',
      lastName: data['last_name'] as String? ?? '',
      fullName: data['full_name'] as String? ?? '',
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      documentType: data['document_type'] as String?,
      documentNumber: data['document_number'] as String? ?? '',
      churchId: (data['church_id'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'document_type': documentType,
        'document_number': documentNumber,
        'church_id': churchId,
      };
}

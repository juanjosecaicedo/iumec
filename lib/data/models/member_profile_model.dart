import '../../domain/entities/member_profile.dart';

double? _parseCoord(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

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
    super.churchName,
    super.churchAddress,
    super.churchCity,
    super.churchLatitude,
    super.churchLongitude,
    super.avatarUrl,
    super.avatarColor,
  });

  factory MemberProfileModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final church = data['church'] is Map<String, dynamic>
        ? data['church'] as Map<String, dynamic>
        : null;
    return MemberProfileModel(
      id: (data['id'] as num).toInt(),
      firstName: data['first_name'] as String? ?? '',
      lastName: data['last_name'] as String? ?? '',
      fullName: data['full_name'] as String? ?? '',
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      documentType: data['document_type'] as String?,
      documentNumber: data['document_number'] as String? ?? '',
      churchId: (data['church_id'] as num?)?.toInt() ??
          (church?['id'] as num?)?.toInt(),
      churchName: (data['church_name'] as String?) ??
          (church?['name'] as String?),
      churchAddress: (data['church_address'] as String?) ??
          (church?['address'] as String?),
      churchCity: (data['church_city'] as String?) ??
          (church?['city'] as String?),
      churchLatitude: _parseCoord(data['church_latitude'] ?? church?['latitude']),
      churchLongitude:
          _parseCoord(data['church_longitude'] ?? church?['longitude']),
      avatarUrl: data['avatar_url'] as String?,
      avatarColor: data['avatar_color'] as String?,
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
        'church_name': churchName,
        'church_address': churchAddress,
        'church_city': churchCity,
        'church_latitude': churchLatitude,
        'church_longitude': churchLongitude,
        'avatar_url': avatarUrl,
        'avatar_color': avatarColor,
      };
}

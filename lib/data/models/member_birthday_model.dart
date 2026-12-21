import '../../domain/entities/member_birthday.dart';

class MemberBirthdayModel extends MemberBirthday {
  const MemberBirthdayModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.fullName,
    required super.birthMonth,
    required super.birthDay,
    required super.birthDate,
    super.color,
    super.avatarUrl,
  });

  factory MemberBirthdayModel.fromJson(Map<String, dynamic> json) {
    return MemberBirthdayModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      birthMonth: (json['birth_month'] as num?)?.toInt() ?? 1,
      birthDay: (json['birth_day'] as num?)?.toInt() ?? 1,
      birthDate: json['birth_date'] as String? ?? '',
      color: json['color'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

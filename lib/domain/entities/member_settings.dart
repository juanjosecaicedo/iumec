import 'member_avatar.dart';

class MemberPreferences {
  final bool notifyPush;
  final bool notifyWhatsapp;
  final bool notifyEmail;
  final bool showBirthdayInCommunity;
  final bool showInChallengeRanking;
  final bool acceptDirectMessages;
  final String preferredLanguage;

  const MemberPreferences({
    this.notifyPush = true,
    this.notifyWhatsapp = true,
    this.notifyEmail = true,
    this.showBirthdayInCommunity = true,
    this.showInChallengeRanking = true,
    this.acceptDirectMessages = true,
    this.preferredLanguage = 'es',
  });

  MemberPreferences copyWith({
    bool? notifyPush,
    bool? notifyWhatsapp,
    bool? notifyEmail,
    bool? showBirthdayInCommunity,
    bool? showInChallengeRanking,
    bool? acceptDirectMessages,
    String? preferredLanguage,
  }) {
    return MemberPreferences(
      notifyPush: notifyPush ?? this.notifyPush,
      notifyWhatsapp: notifyWhatsapp ?? this.notifyWhatsapp,
      notifyEmail: notifyEmail ?? this.notifyEmail,
      showBirthdayInCommunity:
          showBirthdayInCommunity ?? this.showBirthdayInCommunity,
      showInChallengeRanking:
          showInChallengeRanking ?? this.showInChallengeRanking,
      acceptDirectMessages: acceptDirectMessages ?? this.acceptDirectMessages,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}

class FamilyMemberItem {
  final int id;
  final int memberId;
  final String relationship;
  final bool isPrimaryContact;
  final String fullName;
  final String? avatarUrl;

  const FamilyMemberItem({
    required this.id,
    required this.memberId,
    required this.relationship,
    this.isPrimaryContact = false,
    required this.fullName,
    this.avatarUrl,
  });
}

class MemberFamily {
  final int id;
  final String name;
  final int? headMemberId;
  final String? address;
  final List<FamilyMemberItem> members;

  const MemberFamily({
    required this.id,
    required this.name,
    this.headMemberId,
    this.address,
    this.members = const [],
  });
}

class MemberFullProfile {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? documentType;
  final String documentNumber;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? birthDate;
  final String? baptismDate;
  final String? gender;
  final String? maritalStatus;
  final String? occupation;
  final String? emergencyContact;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;
  final int? churchId;
  final String churchName;
  final String? churchAddress;
  final String? churchCity;
  final double? churchLatitude;
  final double? churchLongitude;
  final MemberPreferences preferences;
  final MemberFamily? family;
  final MemberAvatar avatar;

  const MemberFullProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.documentType,
    required this.documentNumber,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.birthDate,
    this.baptismDate,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.emergencyContact,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.churchId,
    required this.churchName,
    this.churchAddress,
    this.churchCity,
    this.churchLatitude,
    this.churchLongitude,
    required this.preferences,
    this.family,
    this.avatar = MemberAvatar.initials,
  });

  /// The same profile with another picture.
  MemberFullProfile withAvatar(MemberAvatar avatar) => MemberFullProfile(
        id: id,
        firstName: firstName,
        lastName: lastName,
        fullName: fullName,
        documentType: documentType,
        documentNumber: documentNumber,
        email: email,
        phone: phone,
        address: address,
        city: city,
        birthDate: birthDate,
        baptismDate: baptismDate,
        gender: gender,
        maritalStatus: maritalStatus,
        occupation: occupation,
        emergencyContact: emergencyContact,
        emergencyContactPhone: emergencyContactPhone,
        emergencyContactRelationship: emergencyContactRelationship,
        churchId: churchId,
        churchName: churchName,
        churchAddress: churchAddress,
        churchCity: churchCity,
        churchLatitude: churchLatitude,
        churchLongitude: churchLongitude,
        preferences: preferences,
        family: family,
        avatar: avatar,
      );
}

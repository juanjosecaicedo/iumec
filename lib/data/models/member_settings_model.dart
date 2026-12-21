import 'dart:convert';
import '../../domain/entities/member_settings.dart';
import 'member_avatar_model.dart';

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round() ?? 0;
}

int? _toIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}

double? _toDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final lower = v.toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return fallback;
}

(String?, String?, String?) _parseEmergencyContact(dynamic raw) {
  if (raw == null) return (null, null, null);
  if (raw is Map) {
    final name = _toStr(raw['name'])?.trim();
    final phone = _toStr(raw['phone'])?.trim();
    final relationship = _toStr(raw['relationship'])?.trim();
    return (
      (name != null && name.isNotEmpty) ? name : null,
      (phone != null && phone.isNotEmpty) ? phone : null,
      (relationship != null && relationship.isNotEmpty) ? relationship : null,
    );
  }
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (null, null, null);
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          return _parseEmergencyContact(decoded);
        }
      } catch (_) {
        // Fall through and treat as plain contact name/string
      }
    }
    return (trimmed, null, null);
  }
  return (_toStr(raw), null, null);
}

class MemberPreferencesModel extends MemberPreferences {
  const MemberPreferencesModel({
    super.notifyPush,
    super.notifyWhatsapp,
    super.notifyEmail,
    super.showBirthdayInCommunity,
    super.showInChallengeRanking,
    super.acceptDirectMessages,
    super.preferredLanguage,
  });

  factory MemberPreferencesModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return MemberPreferencesModel(
      notifyPush: _toBool(data['notify_push'], true),
      notifyWhatsapp: _toBool(data['notify_whatsapp'], true),
      notifyEmail: _toBool(data['notify_email'], true),
      showBirthdayInCommunity:
          _toBool(data['show_birthday_in_community'], true),
      showInChallengeRanking:
          _toBool(data['show_in_challenge_ranking'], true),
      acceptDirectMessages: _toBool(data['accept_direct_messages'], true),
      preferredLanguage: _toStr(data['preferred_language']) ?? 'es',
    );
  }
}

class FamilyMemberItemModel extends FamilyMemberItem {
  const FamilyMemberItemModel({
    required super.id,
    required super.memberId,
    required super.relationship,
    super.isPrimaryContact,
    required super.fullName,
    super.avatarUrl,
  });

  factory FamilyMemberItemModel.fromJson(Map<String, dynamic> json) {
    final m = json['member'] is Map<String, dynamic>
        ? json['member'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final full = _toStr(m['full_name']) ??
        '${_toStr(m['first_name']) ?? ''} ${_toStr(m['last_name']) ?? ''}'
            .trim();
    return FamilyMemberItemModel(
      id: _toInt(json['id']),
      memberId: _toInt(json['member_id'] ?? m['id']),
      relationship: _toStr(json['relationship']) ?? 'other',
      isPrimaryContact: _toBool(json['is_primary_contact'], false),
      fullName: full.isEmpty ? 'Miembro' : full,
      avatarUrl: _toStr(m['avatar_url']),
    );
  }
}

class MemberFamilyModel extends MemberFamily {
  const MemberFamilyModel({
    required super.id,
    required super.name,
    super.headMemberId,
    super.address,
    super.members,
  });

  factory MemberFamilyModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final attrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    final rawMembers = attrs['members'] is List<dynamic>
        ? attrs['members'] as List<dynamic>
        : const <dynamic>[];
    return MemberFamilyModel(
      id: _toInt(data['id'] ?? attrs['id']),
      name: _toStr(attrs['name']) ?? 'Familia',
      headMemberId: attrs['head_member_id'] != null
          ? _toInt(attrs['head_member_id'])
          : null,
      address: _toStr(attrs['address']),
      members: rawMembers
          .whereType<Map<String, dynamic>>()
          .map(FamilyMemberItemModel.fromJson)
          .toList(),
    );
  }
}

class MemberFullProfileModel extends MemberFullProfile {
  const MemberFullProfileModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.fullName,
    super.documentType,
    required super.documentNumber,
    super.email,
    super.phone,
    super.address,
    super.city,
    super.birthDate,
    super.baptismDate,
    super.gender,
    super.maritalStatus,
    super.occupation,
    super.emergencyContact,
    super.emergencyContactPhone,
    super.emergencyContactRelationship,
    super.churchId,
    required super.churchName,
    super.churchAddress,
    super.churchCity,
    super.churchLatitude,
    super.churchLongitude,
    required super.preferences,
    super.family,
    super.avatar,
  });

  factory MemberFullProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final attrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    final church = attrs['church'] is Map<String, dynamic>
        ? attrs['church'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final prefs = attrs['preferences'] is Map<String, dynamic>
        ? attrs['preferences'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawFamily = attrs['family'] is Map<String, dynamic>
        ? attrs['family'] as Map<String, dynamic>
        : null;
    final (emergencyName, emergencyPhone, emergencyRelationship) =
        _parseEmergencyContact(attrs['emergency_contact']);

    return MemberFullProfileModel(
      id: _toInt(data['id'] ?? attrs['id']),
      firstName: _toStr(attrs['first_name']) ?? '',
      lastName: _toStr(attrs['last_name']) ?? '',
      fullName: _toStr(attrs['full_name']) ?? '',
      documentType: _toStr(attrs['document_type']),
      documentNumber: _toStr(attrs['document_number']) ?? '',
      email: _toStr(attrs['email']),
      phone: _toStr(attrs['phone']),
      address: _toStr(attrs['address']),
      city: _toStr(attrs['city']),
      birthDate: _toStr(attrs['birth_date']),
      baptismDate: _toStr(attrs['baptism_date']),
      gender: _toStr(attrs['gender']),
      maritalStatus: _toStr(attrs['marital_status']),
      occupation: _toStr(attrs['occupation']),
      emergencyContact: emergencyName,
      emergencyContactPhone: emergencyPhone,
      emergencyContactRelationship: emergencyRelationship,
      churchId: _toIntOrNull(church['id'] ?? attrs['church_id']),
      churchName: _toStr(church['name']) ?? 'IUMEC',
      churchAddress: _toStr(church['address']),
      churchCity: _toStr(church['city']),
      churchLatitude: _toDoubleOrNull(church['latitude']),
      churchLongitude: _toDoubleOrNull(church['longitude']),
      preferences: MemberPreferencesModel.fromJson(prefs),
      family: rawFamily != null ? MemberFamilyModel.fromJson(rawFamily) : null,
      avatar: MemberAvatarModel.fromAttributes(attrs),
    );
  }
}

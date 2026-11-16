import '../../domain/entities/member_card.dart';

class MemberCardModel extends MemberCard {
  const MemberCardModel({
    required super.id,
    required super.cardCode,
    required super.qrToken,
    super.expiresAt,
    super.expiresInSeconds,
    super.issuedAt,
    super.isActive,
    required super.churchId,
    required super.churchName,
    required super.memberId,
    required super.memberFullName,
    required super.documentNumber,
    super.membershipDate,
    super.memberStatus,
    super.color,
    super.isPastor,
    super.baptized,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.round();
    final s = v.toString();
    return int.tryParse(s) ?? double.tryParse(s)?.round() ?? 0;
  }

  static String? _toStr(dynamic v) {
    if (v == null) return null;
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();
    return null;
  }

  static bool _toBool(dynamic v, [bool fallback = false]) {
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

  static DateTime? _toDate(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString().replaceFirst(' ', 'T'));

  factory MemberCardModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final church = attrs['church'] is Map<String, dynamic>
        ? attrs['church'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final member = attrs['member'] is Map<String, dynamic>
        ? attrs['member'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return MemberCardModel(
      id: _toInt(json['id'] ?? attrs['id']),
      cardCode: _toStr(attrs['card_code']) ?? '',
      qrToken: _toStr(attrs['qr_token']) ?? '',
      expiresAt: _toDate(attrs['expires_at']),
      expiresInSeconds: _toInt(attrs['expires_in_seconds']) == 0
          ? 300
          : _toInt(attrs['expires_in_seconds']),
      issuedAt: _toDate(attrs['issued_at']),
      isActive: _toBool(attrs['is_active'], true),
      churchId: _toInt(church['id']),
      churchName: _toStr(church['name']) ?? 'IUMEC',
      memberId: _toInt(member['id']),
      memberFullName: _toStr(member['full_name']) ??
          '${_toStr(member['first_name']) ?? ''} ${_toStr(member['last_name']) ?? ''}'
              .trim(),
      documentNumber: _toStr(member['document_number']) ?? '',
      membershipDate: _toStr(member['membership_date']),
      memberStatus: _toStr(member['status']),
      color: _toStr(member['color']),
      isPastor: _toBool(member['is_pastor'], false),
      baptized: _toBool(member['baptized'], false),
    );
  }
}

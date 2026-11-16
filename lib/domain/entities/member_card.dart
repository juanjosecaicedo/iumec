class MemberCard {
  final int id;
  final String cardCode;
  final String qrToken;
  final DateTime? expiresAt;
  final int expiresInSeconds;
  final DateTime? issuedAt;
  final bool isActive;
  final int churchId;
  final String churchName;
  final int memberId;
  final String memberFullName;
  final String documentNumber;
  final String? membershipDate;
  final String? memberStatus;
  final String? color;
  final bool isPastor;
  final bool baptized;

  const MemberCard({
    required this.id,
    required this.cardCode,
    required this.qrToken,
    this.expiresAt,
    this.expiresInSeconds = 300,
    this.issuedAt,
    this.isActive = true,
    required this.churchId,
    required this.churchName,
    required this.memberId,
    required this.memberFullName,
    required this.documentNumber,
    this.membershipDate,
    this.memberStatus,
    this.color,
    this.isPastor = false,
    this.baptized = false,
  });
}

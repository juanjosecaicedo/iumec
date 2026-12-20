/// A teacher's call to the guardians ("your child needs you").
class KidAlert {
  final int id;
  final String reason;
  final String reasonLabel;
  final String? message;
  final String status;
  final String? respondedBy;

  const KidAlert({
    required this.id,
    required this.reason,
    required this.reasonLabel,
    this.message,
    this.status = 'sent',
    this.respondedBy,
  });

  bool get isWaiting => status == 'sent';
}

/// One child inside today's check-in.
class KidCheckinItem {
  final int id;
  final String childName;
  final String? roomName;
  final String status;
  final String statusLabel;
  final String? pickedUpBy;
  final KidAlert? alert;

  const KidCheckinItem({
    required this.id,
    required this.childName,
    this.roomName,
    required this.status,
    required this.statusLabel,
    this.pickedUpBy,
    this.alert,
  });

  bool get isInRoom => status == 'checked_in';
  bool get isCheckedOut => status == 'checked_out';
}

/// Today's check-in of the family: the code and QR the parents show.
class KidCheckinPass {
  final int id;
  final String? serviceName;
  final String pickupCode;
  final String qrToken;
  final List<KidCheckinItem> items;

  const KidCheckinPass({
    required this.id,
    this.serviceName,
    required this.pickupCode,
    required this.qrToken,
    this.items = const [],
  });

  KidAlert? get waitingAlert {
    for (final item in items) {
      if (item.isInRoom && item.alert != null && item.alert!.isWaiting) return item.alert;
    }
    return null;
  }

  bool get isActive => items.any((item) => !item.isCheckedOut);
}

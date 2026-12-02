/// Who a reminder is sent to.
enum WorshipReminderAudience {
  pending,
  everyone;

  static WorshipReminderAudience fromValue(String? value) =>
      value == 'everyone' ? everyone : pending;
}

/// "N days before at HH:mm, to this audience", for every plan or one template.
class WorshipReminderRule {
  final int id;
  final int? templateId;
  final int daysBefore;
  final int hour;
  final int minute;
  final WorshipReminderAudience audience;

  const WorshipReminderRule({
    required this.id,
    this.templateId,
    required this.daysBefore,
    required this.hour,
    required this.minute,
    required this.audience,
  });

  /// The time as the API expects it (H:i).
  String get apiTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class ServiceException {
  final String id;
  final String exceptionDate;
  final String type;
  final int? replacementEventId;
  final String? replacementEventTitle;
  final String? overrideStartTime;
  final String? overrideEndTime;
  final bool suppressReminders;
  final String? reason;
  final String? notes;

  const ServiceException({
    required this.id,
    required this.exceptionDate,
    required this.type,
    this.replacementEventId,
    this.replacementEventTitle,
    this.overrideStartTime,
    this.overrideEndTime,
    this.suppressReminders = true,
    this.reason,
    this.notes,
  });

  bool get isCancelled => type == 'cancelled';
  bool get isReplacedByEvent => type == 'replaced_by_event';
  bool get isRescheduled => type == 'rescheduled';

  DateTime? get parsedDate {
    if (exceptionDate.isEmpty) return null;
    return DateTime.tryParse(exceptionDate);
  }

  String get shortDateLabel {
    final dt = parsedDate;
    if (dt == null) return exceptionDate;
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : '';
    return '${dt.day} $m';
  }
}

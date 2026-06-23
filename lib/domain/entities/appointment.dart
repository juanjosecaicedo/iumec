enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled,
  rejected,
  absent;

  static AppointmentStatus fromValue(String v) => AppointmentStatus.values
      .firstWhere((e) => e.name == v, orElse: () => AppointmentStatus.pending);
}

enum AppointmentType {
  inPerson,
  virtual;

  String get apiValue => this == AppointmentType.inPerson ? 'in_person' : 'virtual';

  static AppointmentType fromValue(String v) =>
      v == 'in_person' ? AppointmentType.inPerson : AppointmentType.virtual;
}

class AppointmentCategory {
  final int id;
  final String name;
  final String? description;
  final String color;
  final bool isActive;

  const AppointmentCategory({
    required this.id,
    required this.name,
    required this.color,
    this.description,
    this.isActive = true,
  });
}

class AssigneeSummary {
  final int id;
  final String fullName;
  final String? email;
  final String? phone;
  final bool isPastor;

  const AssigneeSummary({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.isPastor = false,
  });
}

class Appointment {
  final int id;
  final int memberId;
  final int? categoryId;
  final int? assigneeId;
  final AppointmentType type;
  final String typeLabel;
  final AppointmentStatus status;
  final String statusLabel;
  final DateTime scheduledAt;
  final String? notes;
  final String? location;
  final String? meetingLink;
  final String? rejectionReason;
  final String? absenceReason;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final AssigneeSummary? assignee;
  final AppointmentCategory? category;

  const Appointment({
    required this.id,
    required this.memberId,
    required this.type,
    required this.typeLabel,
    required this.status,
    required this.statusLabel,
    required this.scheduledAt,
    this.categoryId,
    this.assigneeId,
    this.notes,
    this.location,
    this.meetingLink,
    this.rejectionReason,
    this.absenceReason,
    this.confirmedAt,
    this.cancelledAt,
    this.assignee,
    this.category,
  });

  bool get isCancellable =>
      status == AppointmentStatus.pending ||
      status == AppointmentStatus.confirmed;
}

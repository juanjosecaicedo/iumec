import '../../domain/entities/volunteering_config.dart';

class VolunteeringConfigModel extends VolunteeringConfig {
  const VolunteeringConfigModel({
    required super.enabled,
    required super.enforceCapacity,
    required super.allowWaitlist,
    required super.requireApproval,
    required super.allowMultipleActivePerMember,
    required super.allowSelfWithdrawal,
    required super.withdrawalNoticeHours,
    required super.reminderDaysBeforeStart,
    required super.autoCloseAfterEndDate,
    required super.notifyCoordinatorOnEnrollment,
  });

  factory VolunteeringConfigModel.fromJson(Map<String, dynamic> json) {
    return VolunteeringConfigModel(
      enabled: json['volunteering_enabled'] as bool? ?? false,
      enforceCapacity: json['volunteering_enforce_capacity'] as bool? ?? true,
      allowWaitlist: json['volunteering_allow_waitlist'] as bool? ?? false,
      requireApproval: json['volunteering_require_approval'] as bool? ?? false,
      allowMultipleActivePerMember:
          json['volunteering_allow_multiple_active_per_member'] as bool? ??
          true,
      allowSelfWithdrawal:
          json['volunteering_allow_self_withdrawal'] as bool? ?? true,
      withdrawalNoticeHours:
          (json['volunteering_withdrawal_notice_hours'] as num?)?.toInt() ??
          24,
      reminderDaysBeforeStart:
          (json['volunteering_reminder_days_before_start'] as num?)
              ?.toInt() ??
          2,
      autoCloseAfterEndDate:
          json['volunteering_auto_close_after_end_date'] as bool? ?? true,
      notifyCoordinatorOnEnrollment:
          json['volunteering_notify_coordinator_on_enrollment'] as bool? ??
          true,
    );
  }
}

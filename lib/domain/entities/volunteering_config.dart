class VolunteeringConfig {
  final bool enabled;
  final bool enforceCapacity;
  final bool allowWaitlist;
  final bool requireApproval;
  final bool allowMultipleActivePerMember;
  final bool allowSelfWithdrawal;
  final int withdrawalNoticeHours;
  final int reminderDaysBeforeStart;
  final bool autoCloseAfterEndDate;
  final bool notifyCoordinatorOnEnrollment;

  const VolunteeringConfig({
    required this.enabled,
    required this.enforceCapacity,
    required this.allowWaitlist,
    required this.requireApproval,
    required this.allowMultipleActivePerMember,
    required this.allowSelfWithdrawal,
    required this.withdrawalNoticeHours,
    required this.reminderDaysBeforeStart,
    required this.autoCloseAfterEndDate,
    required this.notifyCoordinatorOnEnrollment,
  });

  static const disabled = VolunteeringConfig(
    enabled: false,
    enforceCapacity: true,
    allowWaitlist: false,
    requireApproval: false,
    allowMultipleActivePerMember: true,
    allowSelfWithdrawal: true,
    withdrawalNoticeHours: 24,
    reminderDaysBeforeStart: 2,
    autoCloseAfterEndDate: true,
    notifyCoordinatorOnEnrollment: true,
  );
}

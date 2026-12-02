/// A person or position the template could not or did not fully fill.
class WorshipTemplateIssue {
  final int? memberId;
  final String? fullName;
  final String? positionName;

  /// Why a person was skipped; for warnings, the type of the first conflict.
  final String? reason;

  const WorshipTemplateIssue({
    this.memberId,
    this.fullName,
    this.positionName,
    this.reason,
  });
}

/// What happened when a plan was created from a template.
class WorshipTemplatePlanResult {
  final int planId;
  final List<WorshipTemplateIssue> skipped;
  final List<WorshipTemplateIssue> warnings;
  final List<WorshipTemplateIssue> openPositions;
  final int scheduledCount;

  const WorshipTemplatePlanResult({
    required this.planId,
    this.skipped = const [],
    this.warnings = const [],
    this.openPositions = const [],
    this.scheduledCount = 0,
  });
}

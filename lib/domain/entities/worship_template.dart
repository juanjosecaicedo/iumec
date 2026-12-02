/// One moment of the setlist a template copies into every plan.
class WorshipTemplateMoment {
  final String title;
  final String? description;
  final int? durationMinutes;

  const WorshipTemplateMoment({
    required this.title,
    this.description,
    this.durationMinutes,
  });
}

/// A position of the template, optionally with the person already chosen.
class WorshipTemplateSlot {
  final int positionId;
  final String positionName;
  final int? memberId;
  final String? fullName;
  final int? teamId;

  const WorshipTemplateSlot({
    required this.positionId,
    this.positionName = '',
    this.memberId,
    this.fullName,
    this.teamId,
  });
}

class WorshipTemplate {
  final int id;
  final String name;
  final String? planTitle;
  final String? notes;
  final List<WorshipTemplateMoment> moments;
  final List<WorshipTemplateSlot> slots;

  const WorshipTemplate({
    required this.id,
    required this.name,
    this.planTitle,
    this.notes,
    this.moments = const [],
    this.slots = const [],
  });
}

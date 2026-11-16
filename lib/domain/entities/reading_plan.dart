class ReadingPlanDay {
  final int id;
  final int readingPlanId;
  final int dayNumber;
  final String title;
  final String scriptureReference;
  final String devotionalContent;
  final String? reflectionQuestion;

  const ReadingPlanDay({
    required this.id,
    required this.readingPlanId,
    required this.dayNumber,
    required this.title,
    required this.scriptureReference,
    required this.devotionalContent,
    this.reflectionQuestion,
  });
}

class ReadingPlan {
  final int id;
  final int? churchId;
  final bool isGlobal;
  final String title;
  final String? description;
  final int durationDays;
  final String category;
  final bool isPublished;
  final int daysCount;
  final bool isEnrolled;
  final int currentDay;
  final int streakDays;
  final int completedDaysCount;
  final int progressPercentage;
  final DateTime? completedAt;
  final List<int> completedDayIds;
  final Map<String, String> notesByDay;
  final List<ReadingPlanDay> days;

  const ReadingPlan({
    required this.id,
    this.churchId,
    this.isGlobal = false,
    required this.title,
    this.description,
    required this.durationDays,
    required this.category,
    this.isPublished = true,
    this.daysCount = 0,
    this.isEnrolled = false,
    this.currentDay = 1,
    this.streakDays = 0,
    this.completedDaysCount = 0,
    this.progressPercentage = 0,
    this.completedAt,
    this.completedDayIds = const [],
    this.notesByDay = const {},
    this.days = const [],
  });

  bool get isCompleted => completedAt != null || progressPercentage >= 100;
}

class ReadingPlanPage {
  final List<ReadingPlan> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const ReadingPlanPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

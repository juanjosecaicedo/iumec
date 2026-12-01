import 'course_assessment.dart';

class CourseCertificateSummary {
  final int id;
  final String certificateCode;
  final DateTime? issuedAt;

  const CourseCertificateSummary({
    required this.id,
    required this.certificateCode,
    this.issuedAt,
  });
}

class CourseCertificateDetail {
  final int id;
  final String certificateCode;
  final DateTime? issuedAt;
  final int courseId;
  final int courseEnrollmentId;
  final String courseName;
  final String memberName;
  final String churchName;

  const CourseCertificateDetail({
    required this.id,
    required this.certificateCode,
    this.issuedAt,
    required this.courseId,
    required this.courseEnrollmentId,
    required this.courseName,
    required this.memberName,
    required this.churchName,
  });
}

class CourseLessonResourceFile {
  final int id;
  final String name;
  final String originalName;
  final String fileType;
  final String fileExtension;
  final int size;
  final String url;

  const CourseLessonResourceFile({
    required this.id,
    required this.name,
    required this.originalName,
    required this.fileType,
    required this.fileExtension,
    required this.size,
    required this.url,
  });
}

class CourseLesson {
  final int id;
  final int courseId;
  final String name;
  final String? content;
  final int order;
  final int? durationMinutes;
  final bool isPublished;
  final String? videoUrl;
  final int? videoFileId;
  final String? videoFileUrl;
  final int? thumbnailFileId;
  final String? thumbnailUrl;
  final int videoViewsCount;
  final DateTime? lastWatchedAt;
  final List<CourseLessonResourceFile> resources;

  /// The quiz of this lesson, when the course has one published.
  final AssessmentSummary? assessment;
  final int commentsCount;

  const CourseLesson({
    required this.id,
    required this.courseId,
    required this.name,
    this.content,
    required this.order,
    this.durationMinutes,
    this.isPublished = true,
    this.videoUrl,
    this.videoFileId,
    this.videoFileUrl,
    this.thumbnailFileId,
    this.thumbnailUrl,
    this.videoViewsCount = 0,
    this.lastWatchedAt,
    this.resources = const [],
    this.assessment,
    this.commentsCount = 0,
  });

  bool get hasVideo =>
      (videoFileUrl != null && videoFileUrl!.trim().isNotEmpty) ||
      (videoUrl != null && videoUrl!.trim().isNotEmpty);

  String? get effectiveVideoUrl =>
      (videoFileUrl != null && videoFileUrl!.trim().isNotEmpty)
          ? videoFileUrl
          : videoUrl;

  bool get isUploadedVideo =>
      videoFileUrl != null && videoFileUrl!.trim().isNotEmpty;
}

class CourseTutor {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;

  const CourseTutor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
  });
}

class Course {
  final int id;
  final int churchId;
  final String name;
  final String? description;
  final String level;
  final String status;
  final bool isPublicToMembers;
  final bool isUnderConstruction;
  final int? thumbnailFileId;
  final String? thumbnailUrl;
  final int lessonsCount;
  final bool isEnrolled;
  final int? enrollmentId;
  final String? enrollmentStatus;
  final int progressPercentage;
  final List<int> completedLessonIds;
  final CourseCertificateSummary? certificate;
  final List<CourseLesson> lessons;
  final List<CourseTutor> tutors;

  /// Final exam, opened once every lesson is completed.
  final AssessmentSummary? finalAssessment;

  /// Average of the best score of each evaluation taken; null before any.
  final double? grade;

  const Course({
    required this.id,
    required this.churchId,
    required this.name,
    this.description,
    required this.level,
    required this.status,
    this.isPublicToMembers = true,
    this.isUnderConstruction = false,
    this.thumbnailFileId,
    this.thumbnailUrl,
    this.lessonsCount = 0,
    this.isEnrolled = false,
    this.enrollmentId,
    this.enrollmentStatus,
    this.progressPercentage = 0,
    this.completedLessonIds = const [],
    this.certificate,
    this.lessons = const [],
    this.tutors = const [],
    this.finalAssessment,
    this.grade,
  });

  String get tutorsLabel => tutors.map((t) => t.fullName).join(', ');
}

class CourseEnrollment {
  final int id;
  final int courseId;
  final int memberId;
  final DateTime? enrolledAt;
  final String status;
  final int progress;
  final DateTime? completedAt;
  final String courseName;
  final String? courseDescription;
  final String courseLevel;
  final int lessonsCount;
  final CourseCertificateSummary? certificate;

  const CourseEnrollment({
    required this.id,
    required this.courseId,
    required this.memberId,
    this.enrolledAt,
    required this.status,
    required this.progress,
    this.completedAt,
    required this.courseName,
    this.courseDescription,
    required this.courseLevel,
    this.lessonsCount = 0,
    this.certificate,
  });

  bool get isComplete => status == 'complete' || progress >= 100;
}

class CoursePage {
  final List<Course> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const CoursePage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

class CourseEnrollmentPage {
  final List<CourseEnrollment> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const CourseEnrollmentPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

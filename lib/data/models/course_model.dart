import '../../domain/entities/course.dart';
import 'course_assessment_model.dart';
import 'json_readers.dart';

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round();
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final lower = v.toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return fallback;
}

DateTime? _toDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString().replaceFirst(' ', 'T'));

class CourseCertificateSummaryModel extends CourseCertificateSummary {
  const CourseCertificateSummaryModel({
    required super.id,
    required super.certificateCode,
    super.issuedAt,
  });

  factory CourseCertificateSummaryModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return CourseCertificateSummaryModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      certificateCode: _toStr(attrs['certificate_code']) ?? '',
      issuedAt: _toDate(attrs['issued_at']),
    );
  }
}

class CourseCertificateDetailModel extends CourseCertificateDetail {
  const CourseCertificateDetailModel({
    required super.id,
    required super.certificateCode,
    super.issuedAt,
    required super.courseId,
    required super.courseEnrollmentId,
    required super.courseName,
    required super.memberName,
    required super.churchName,
  });

  factory CourseCertificateDetailModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return CourseCertificateDetailModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      certificateCode: _toStr(attrs['certificate_code']) ?? '',
      issuedAt: _toDate(attrs['issued_at']),
      courseId: _toInt(attrs['course_id']) ?? 0,
      courseEnrollmentId: _toInt(attrs['course_enrollment_id']) ?? 0,
      courseName: _toStr(attrs['course_name']) ?? '',
      memberName: _toStr(attrs['member_name']) ?? '',
      churchName: _toStr(attrs['church_name']) ?? '',
    );
  }
}

class CourseLessonResourceFileModel extends CourseLessonResourceFile {
  const CourseLessonResourceFileModel({
    required super.id,
    required super.name,
    required super.originalName,
    required super.fileType,
    required super.fileExtension,
    required super.size,
    required super.url,
  });

  factory CourseLessonResourceFileModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return CourseLessonResourceFileModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      name: _toStr(attrs['name']) ?? _toStr(attrs['original_name']) ?? 'Documento',
      originalName: _toStr(attrs['original_name']) ?? '',
      fileType: _toStr(attrs['file_type']) ?? '',
      fileExtension: _toStr(attrs['file_extension']) ?? '',
      size: _toInt(attrs['size']) ?? 0,
      url: _toStr(attrs['url']) ?? '',
    );
  }
}

class CourseLessonModel extends CourseLesson {
  const CourseLessonModel({
    required super.id,
    required super.courseId,
    required super.name,
    super.content,
    required super.order,
    super.durationMinutes,
    super.isPublished,
    super.videoUrl,
    super.videoFileId,
    super.videoFileUrl,
    super.thumbnailFileId,
    super.thumbnailUrl,
    super.videoViewsCount,
    super.lastWatchedAt,
    super.resources,
    super.assessment,
    super.commentsCount,
  });

  factory CourseLessonModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final rawResources = attrs['resources'] is List<dynamic>
        ? attrs['resources'] as List<dynamic>
        : const <dynamic>[];
    final rawVideoFile = attrs['video_file'] is Map<String, dynamic>
        ? attrs['video_file'] as Map<String, dynamic>
        : null;
    final rawThumbFile = attrs['thumbnail_file'] is Map<String, dynamic>
        ? attrs['thumbnail_file'] as Map<String, dynamic>
        : null;

    return CourseLessonModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      courseId: _toInt(attrs['course_id']) ?? 0,
      name: _toStr(attrs['name']) ?? '',
      content: _toStr(attrs['content']),
      order: _toInt(attrs['order']) ?? 0,
      durationMinutes: _toInt(attrs['duration_minutes']),
      isPublished: _toBool(attrs['is_published'], true),
      videoUrl: _toStr(attrs['video_url']),
      videoFileId: _toInt(attrs['video_file_id']),
      videoFileUrl: _toStr(attrs['video_file_url']) ?? _toStr(rawVideoFile?['url']),
      thumbnailFileId: _toInt(attrs['thumbnail_file_id']),
      thumbnailUrl: _toStr(attrs['thumbnail_url']) ?? _toStr(rawThumbFile?['url']),
      videoViewsCount: _toInt(attrs['video_views_count']) ?? 0,
      lastWatchedAt: _toDate(attrs['last_watched_at']),
      resources: rawResources
          .whereType<Map<String, dynamic>>()
          .map(CourseLessonResourceFileModel.fromJson)
          .toList(),
      assessment: AssessmentSummaryModel.maybe(attrs['assessment']),
      commentsCount: _toInt(attrs['comments_count']) ?? 0,
    );
  }
}

class CourseTutorModel extends CourseTutor {
  const CourseTutorModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.fullName,
  });

  factory CourseTutorModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final first = _toStr(attrs['first_name']) ?? '';
    final last = _toStr(attrs['last_name']) ?? '';
    final full = _toStr(attrs['full_name']) ?? '$first $last'.trim();
    return CourseTutorModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      firstName: first,
      lastName: last,
      fullName: full,
    );
  }
}

class CourseModel extends Course {
  const CourseModel({
    required super.id,
    required super.churchId,
    required super.name,
    super.description,
    required super.level,
    required super.status,
    super.isPublicToMembers,
    super.isUnderConstruction,
    super.thumbnailFileId,
    super.thumbnailUrl,
    super.lessonsCount,
    super.isEnrolled,
    super.enrollmentId,
    super.enrollmentStatus,
    super.progressPercentage,
    super.completedLessonIds,
    super.certificate,
    super.lessons,
    super.tutors,
    super.finalAssessment,
    super.grade,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final rawCert = attrs['certificate'] is Map<String, dynamic>
        ? attrs['certificate'] as Map<String, dynamic>
        : null;
    final rawThumbFile = attrs['thumbnail_file'] is Map<String, dynamic>
        ? attrs['thumbnail_file'] as Map<String, dynamic>
        : null;
    final rawLessons = attrs['lessons'] is List<dynamic>
        ? attrs['lessons'] as List<dynamic>
        : const <dynamic>[];
    final rawCompleted = attrs['completed_lesson_ids'] is List<dynamic>
        ? attrs['completed_lesson_ids'] as List<dynamic>
        : const <dynamic>[];
    final rawTutors = attrs['tutors'] is List<dynamic>
        ? attrs['tutors'] as List<dynamic>
        : const <dynamic>[];

    return CourseModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']) ?? 0,
      name: _toStr(attrs['name']) ?? '',
      description: _toStr(attrs['description']),
      level: _toStr(attrs['level']) ?? 'basic',
      status: _toStr(attrs['status']) ?? 'active',
      isPublicToMembers: _toBool(attrs['is_public_to_members'], true),
      isUnderConstruction: _toBool(attrs['is_under_construction'], false),
      thumbnailFileId: _toInt(attrs['thumbnail_file_id']),
      thumbnailUrl: _toStr(attrs['thumbnail_url']) ?? _toStr(rawThumbFile?['url']),
      lessonsCount: _toInt(attrs['lessons_count']) ?? rawLessons.length,
      isEnrolled: _toBool(attrs['is_enrolled'], false),
      enrollmentId: _toInt(attrs['enrollment_id']),
      enrollmentStatus: _toStr(attrs['enrollment_status']),
      progressPercentage: _toInt(attrs['progress_percentage']) ?? 0,
      completedLessonIds: rawCompleted.map((e) => _toInt(e) ?? 0).toList(),
      certificate: rawCert != null
          ? CourseCertificateSummaryModel.fromJson(rawCert)
          : null,
      lessons: rawLessons
          .whereType<Map<String, dynamic>>()
          .map(CourseLessonModel.fromJson)
          .toList(),
      tutors: rawTutors
          .whereType<Map<String, dynamic>>()
          .map(CourseTutorModel.fromJson)
          .toList(),
      finalAssessment: AssessmentSummaryModel.maybe(attrs['final_assessment']),
      grade: readDouble(attrs['grade']),
    );
  }
}

class CourseEnrollmentModel extends CourseEnrollment {
  const CourseEnrollmentModel({
    required super.id,
    required super.courseId,
    required super.memberId,
    super.enrolledAt,
    required super.status,
    required super.progress,
    super.completedAt,
    required super.courseName,
    super.courseDescription,
    required super.courseLevel,
    super.lessonsCount,
    super.certificate,
  });

  factory CourseEnrollmentModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final relationships = json['relationships'] is Map<String, dynamic>
        ? json['relationships'] as Map<String, dynamic>
        : null;
    final rawCourse = attrs['course'] is Map<String, dynamic>
        ? attrs['course'] as Map<String, dynamic>
        : (relationships?['course'] is Map<String, dynamic>
            ? relationships!['course'] as Map<String, dynamic>
            : null);
    final courseData = rawCourse?['data'] is Map<String, dynamic>
        ? rawCourse!['data'] as Map<String, dynamic>
        : rawCourse;
    final courseAttrs = courseData?['attributes'] is Map<String, dynamic>
        ? courseData!['attributes'] as Map<String, dynamic>
        : courseData;
    final rawCert = attrs['certificate'] is Map<String, dynamic>
        ? attrs['certificate'] as Map<String, dynamic>
        : null;

    return CourseEnrollmentModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      courseId: _toInt(attrs['course_id']) ?? _toInt(courseData?['id']) ?? 0,
      memberId: _toInt(attrs['member_id']) ?? 0,
      enrolledAt: _toDate(attrs['enrolled_at']),
      status: _toStr(attrs['status']) ?? 'enrolled',
      progress: _toInt(attrs['progress']) ?? 0,
      completedAt: _toDate(attrs['completed_at']),
      courseName: _toStr(courseAttrs?['name']) ?? '',
      courseDescription: _toStr(courseAttrs?['description']),
      courseLevel: _toStr(courseAttrs?['level']) ?? 'basic',
      lessonsCount: _toInt(courseAttrs?['lessons_count']) ?? 0,
      certificate: rawCert != null
          ? CourseCertificateSummaryModel.fromJson(rawCert)
          : null,
    );
  }
}

class CoursePageModel extends CoursePage {
  const CoursePageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory CoursePageModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] is List<dynamic>
        ? json['data'] as List<dynamic>
        : const <dynamic>[];
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(CourseModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return CoursePageModel(
      items: items,
      currentPage: _toInt(meta?['current_page']) ?? 1,
      lastPage: _toInt(meta?['last_page']) ?? 1,
      total: _toInt(meta?['total']) ?? items.length,
    );
  }
}

class CourseEnrollmentPageModel extends CourseEnrollmentPage {
  const CourseEnrollmentPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory CourseEnrollmentPageModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] is List<dynamic>
        ? json['data'] as List<dynamic>
        : const <dynamic>[];
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(CourseEnrollmentModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return CourseEnrollmentPageModel(
      items: items,
      currentPage: _toInt(meta?['current_page']) ?? 1,
      lastPage: _toInt(meta?['last_page']) ?? 1,
      total: _toInt(meta?['total']) ?? items.length,
    );
  }
}

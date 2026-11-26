import '../entities/course.dart';

abstract class CourseRepository {
  Future<CoursePage> getCourses({
    required int memberId,
    String? level,
    String? search,
    int page = 1,
    int perPage = 15,
  });

  Future<Course> getCourseDetail({
    required int courseId,
    required int memberId,
  });

  Future<CourseEnrollment> enrollInCourse({
    required int courseId,
    required int memberId,
  });

  Future<CourseEnrollmentPage> getMyEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  });

  Future<CourseEnrollment> completeLesson({
    required int lessonId,
    required int memberId,
  });

  Future<int> recordLessonVideoView({
    required int lessonId,
    required int memberId,
  });

  Future<CourseCertificateDetail> getCertificate({
    required int enrollmentId,
    required int memberId,
  });
}

import 'package:injectable/injectable.dart';
import '../../domain/entities/course.dart';
import '../../domain/repositories/course_repository.dart';
import '../sources/remote/course_remote_data_source.dart';

@LazySingleton(as: CourseRepository)
class CourseRepositoryImpl implements CourseRepository {
  final CourseRemoteDataSource _remote;
  const CourseRepositoryImpl(this._remote);

  @override
  Future<CoursePage> getCourses({
    required int memberId,
    String? level,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _remote.getCourses(
        memberId: memberId,
        level: level,
        search: search,
        page: page,
        perPage: perPage,
      );

  @override
  Future<Course> getCourseDetail({
    required int courseId,
    required int memberId,
  }) => _remote.getCourseDetail(courseId: courseId, memberId: memberId);

  @override
  Future<CourseEnrollment> enrollInCourse({
    required int courseId,
    required int memberId,
  }) => _remote.enrollInCourse(courseId: courseId, memberId: memberId);

  @override
  Future<CourseEnrollmentPage> getMyEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _remote.getMyEnrollments(
        memberId: memberId,
        page: page,
        perPage: perPage,
      );

  @override
  Future<CourseEnrollment> completeLesson({
    required int lessonId,
    required int memberId,
  }) => _remote.completeLesson(lessonId: lessonId, memberId: memberId);

  @override
  Future<int> recordLessonVideoView({
    required int lessonId,
    required int memberId,
  }) => _remote.recordLessonVideoView(lessonId: lessonId, memberId: memberId);

  @override
  Future<CourseCertificateDetail> getCertificate({
    required int enrollmentId,
    required int memberId,
  }) => _remote.getCertificate(enrollmentId: enrollmentId, memberId: memberId);
}

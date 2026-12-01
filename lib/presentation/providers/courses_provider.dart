import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/course.dart';
import '../../domain/usecases/complete_course_lesson_usecase.dart';
import '../../domain/usecases/enroll_course_usecase.dart';
import '../../domain/usecases/get_course_certificate_usecase.dart';
import '../../domain/usecases/get_course_detail_usecase.dart';
import '../../domain/usecases/get_courses_usecase.dart';
import '../../domain/usecases/get_my_course_enrollments_usecase.dart';
import '../../domain/usecases/record_course_lesson_video_view_usecase.dart';

@lazySingleton
class CoursesProvider extends ChangeNotifier {
  final GetCoursesUseCase _getCourses;
  final GetCourseDetailUseCase _getDetail;
  final EnrollCourseUseCase _enroll;
  final GetMyCourseEnrollmentsUseCase _getEnrollments;
  final CompleteCourseLessonUseCase _completeLesson;
  final GetCourseCertificateUseCase _getCertificate;
  final RecordCourseLessonVideoViewUseCase _recordVideoView;

  CoursesProvider(
    this._getCourses,
    this._getDetail,
    this._enroll,
    this._getEnrollments,
    this._completeLesson,
    this._getCertificate,
    this._recordVideoView,
  );

  List<Course> _catalog = [];
  int _catalogPage = 0;
  int _catalogLastPage = 1;
  bool _catalogLoading = false;
  String? _catalogError;
  String? _levelFilter;

  List<CourseEnrollment> _enrollments = [];
  int _enrollPage = 0;
  int _enrollLastPage = 1;
  bool _enrollLoading = false;
  String? _enrollError;

  Course? _selectedCourse;
  bool _detailLoading = false;
  String? _detailError;
  bool _submitting = false;
  int? _completingLessonId;
  String? _actionError;

  CourseCertificateDetail? _certificate;
  bool _certLoading = false;
  String? _certError;

  List<Course> get catalog => _catalog;
  bool get catalogLoading => _catalogLoading;
  String? get catalogError => _catalogError;
  bool get catalogHasMore => _catalogPage < _catalogLastPage;
  String? get levelFilter => _levelFilter;

  List<CourseEnrollment> get enrollments => _enrollments;
  bool get enrollLoading => _enrollLoading;
  String? get enrollError => _enrollError;
  bool get enrollHasMore => _enrollPage < _enrollLastPage;

  Course? get selectedCourse => _selectedCourse;
  bool get detailLoading => _detailLoading;
  String? get detailError => _detailError;
  bool get submitting => _submitting;
  int? get completingLessonId => _completingLessonId;
  String? get actionError => _actionError;

  CourseCertificateDetail? get certificate => _certificate;
  bool get certLoading => _certLoading;
  String? get certError => _certError;

  Future<void> loadCatalog(int memberId, {String? level}) async {
    if (_catalogLoading) return;
    _levelFilter = level;
    _catalogLoading = true;
    _catalogError = null;
    notifyListeners();
    try {
      final page = await _getCourses(
        memberId: memberId,
        level: _levelFilter,
        page: 1,
      );
      _catalog = page.items;
      _catalogPage = page.currentPage;
      _catalogLastPage = page.lastPage;
    } on Failure catch (f) {
      _catalogError = f.message;
    } catch (_) {
      _catalogError = 'Error inesperado al cargar los cursos.';
    } finally {
      _catalogLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreCatalog(int memberId) async {
    if (_catalogLoading || !catalogHasMore) return;
    try {
      final page = await _getCourses(
        memberId: memberId,
        level: _levelFilter,
        page: _catalogPage + 1,
      );
      _catalog = [..._catalog, ...page.items];
      _catalogPage = page.currentPage;
      _catalogLastPage = page.lastPage;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadEnrollments(int memberId) async {
    if (_enrollLoading) return;
    _enrollLoading = true;
    _enrollError = null;
    notifyListeners();
    try {
      final page = await _getEnrollments(memberId: memberId, page: 1);
      _enrollments = page.items;
      _enrollPage = page.currentPage;
      _enrollLastPage = page.lastPage;
    } on Failure catch (f) {
      _enrollError = f.message;
    } catch (_) {
      _enrollError = 'Error inesperado al cargar tus cursos.';
    } finally {
      _enrollLoading = false;
      notifyListeners();
    }
  }

  /// [silent] keeps the current course on screen while it refreshes
  /// (after an evaluation, for example) and ignores a failed refresh.
  Future<void> loadDetail({required int courseId, required int memberId, bool silent = false}) async {
    if (silent && _selectedCourse != null) {
      try {
        _selectedCourse = await _getDetail(courseId: courseId, memberId: memberId);
        notifyListeners();
      } catch (_) {}
      return;
    }
    _detailLoading = true;
    _detailError = null;
    notifyListeners();
    try {
      _selectedCourse = await _getDetail(courseId: courseId, memberId: memberId);
    } on Failure catch (f) {
      _detailError = f.message;
    } catch (_) {
      _detailError = 'Error inesperado al cargar el curso.';
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }

  Future<bool> enroll({required int courseId, required int memberId}) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await _enroll(courseId: courseId, memberId: memberId);
      await Future.wait([
        loadDetail(courseId: courseId, memberId: memberId),
        loadCatalog(memberId, level: _levelFilter),
        loadEnrollments(memberId),
      ]);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo completar la inscripción.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<CourseEnrollment?> completeLesson({
    required int lessonId,
    required int courseId,
    required int memberId,
  }) async {
    if (_completingLessonId != null) return null;
    _completingLessonId = lessonId;
    _actionError = null;
    notifyListeners();
    try {
      final updated = await _completeLesson(
        lessonId: lessonId,
        memberId: memberId,
      );
      await Future.wait([
        loadDetail(courseId: courseId, memberId: memberId),
        loadEnrollments(memberId),
      ]);
      return updated;
    } on Failure catch (f) {
      _actionError = f.message;
      return null;
    } catch (_) {
      _actionError = 'No se pudo marcar la lección como completada.';
      return null;
    } finally {
      _completingLessonId = null;
      notifyListeners();
    }
  }

  Future<void> loadCertificate({
    required int enrollmentId,
    required int memberId,
  }) async {
    _certLoading = true;
    _certError = null;
    notifyListeners();
    try {
      _certificate = await _getCertificate(
        enrollmentId: enrollmentId,
        memberId: memberId,
      );
    } on Failure catch (f) {
      _certError = f.message;
    } catch (_) {
      _certError = 'No se pudo cargar el certificado.';
    } finally {
      _certLoading = false;
      notifyListeners();
    }
  }

  Future<void> recordVideoView({
    required int lessonId,
    required int courseId,
    required int memberId,
  }) async {
    try {
      await _recordVideoView(lessonId: lessonId, memberId: memberId);
      await loadDetail(courseId: courseId, memberId: memberId);
    } catch (_) {}
  }
}

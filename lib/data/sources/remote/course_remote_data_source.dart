import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/course_model.dart';

@lazySingleton
class CourseRemoteDataSource {
  final http.Client _client;
  const CourseRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<CoursePageModel> getCourses({
    required int memberId,
    String? level,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (level != null && level.isNotEmpty) 'level': level,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };
      final uri = Uri.parse('$_base/courses').replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return CoursePageModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'cargar los cursos');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CourseModel> getCourseDetail({
    required int courseId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/courses/$courseId',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return CourseModel.fromJson(body['data'] as Map<String, dynamic>? ?? body);
      }
      _throwForStatus(response, 'cargar el curso');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CourseEnrollmentModel> enrollInCourse({
    required int courseId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/courses/$courseId/enroll'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return CourseEnrollmentModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'inscribirte en el curso');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CourseEnrollmentPageModel> getMyEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse('$_base/course-enrollments').replace(
        queryParameters: {
          'member_id': memberId.toString(),
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return CourseEnrollmentPageModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'cargar tus cursos');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CourseEnrollmentModel> completeLesson({
    required int lessonId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/course-lessons/$lessonId/complete'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return CourseEnrollmentModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'completar la lección');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<int> recordLessonVideoView({
    required int lessonId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/course-lessons/$lessonId/video-view'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        final count = data['video_views_count'];
        return count is int ? count : int.tryParse('$count') ?? 1;
      }
      _throwForStatus(response, 'registrar visualización del video');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CourseCertificateDetailModel> getCertificate({
    required int enrollmentId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/course-enrollments/$enrollmentId/certificate',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return CourseCertificateDetailModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'cargar el certificado');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Never _throwForStatus(http.Response response, String action) {
    final decoded = _tryDecode(response.body);
    final message = decoded?['message'] as String?;
    if (response.statusCode == 422) {
      throw ValidationFailure(message ?? 'Datos inválidos al $action.');
    }
    if (response.statusCode == 403) {
      throw ForbiddenFailure(
        message ?? 'No tienes permiso para realizar esta acción.',
      );
    }
    if (response.statusCode == 404) {
      throw NotFoundFailure(message ?? 'Recurso no encontrado.');
    }
    if (response.statusCode == 429) {
      throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode} al $action.');
  }

  Map<String, dynamic>? _tryDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}

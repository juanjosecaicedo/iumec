import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/course_model.dart';
import 'package:iumec/data/sources/remote/course_remote_data_source.dart';

void main() {
  test('CourseModel and CoursePageModel parse JSON:API response', () {
    final page = CoursePageModel.fromJson({
      'data': [
        {
          'id': '1',
          'type': 'courses',
          'attributes': {
            'church_id': 2,
            'name': 'Fundamentos de la Fe',
            'description': 'Curso inicial',
            'level': 'basic',
            'status': 'active',
            'is_public_to_members': true,
            'lessons_count': 4,
            'is_enrolled': true,
            'enrollment_id': 9,
            'progress_percentage': 50,
            'completed_lesson_ids': [10, 11],
          },
        },
      ],
      'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
    });

    expect(page.items.length, 1);
    final c = page.items.first;
    expect(c.id, 1);
    expect(c.name, 'Fundamentos de la Fe');
    expect(c.isEnrolled, isTrue);
    expect(c.progressPercentage, 50);
    expect(c.completedLessonIds, [10, 11]);
  });

  test('CourseRemoteDataSource enroll, completeLesson, and getCertificate',
      () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/enroll')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9',
              'type': 'course_enrollments',
              'attributes': {
                'course_id': 1,
                'member_id': 4,
                'status': 'enrolled',
                'progress': 0,
                'course': {'id': 1, 'name': 'Fundamentos', 'level': 'basic'},
              },
            },
          }),
          201,
        );
      }
      if (req.url.path.endsWith('/complete')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9',
              'type': 'course_enrollments',
              'attributes': {
                'course_id': 1,
                'member_id': 4,
                'status': 'complete',
                'progress': 100,
                'certificate': {
                  'id': 3,
                  'certificate_code': 'uuid-1234',
                  'issued_at': '2026-11-15T22:00:00Z',
                },
              },
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': {
            'id': '3',
            'type': 'course_certificates',
            'attributes': {
              'certificate_code': 'uuid-1234',
              'issued_at': '2026-11-15T22:00:00Z',
              'church_id': 2,
              'course_enrollment_id': 9,
              'member_id': 4,
              'course_id': 1,
              'course_name': 'Fundamentos',
              'member_name': 'María López',
              'church_name': 'IUMEC Central',
            },
          },
        }),
        200,
      );
    });

    final ds = CourseRemoteDataSource(client);
    final enrolled = await ds.enrollInCourse(courseId: 1, memberId: 4);
    expect(enrolled.id, 9);
    expect(enrolled.courseName, 'Fundamentos');

    final completed = await ds.completeLesson(lessonId: 10, memberId: 4);
    expect(completed.isComplete, isTrue);
    expect(completed.certificate?.certificateCode, 'uuid-1234');

    final cert = await ds.getCertificate(enrollmentId: 9, memberId: 4);
    expect(cert, isA<CourseCertificateDetailModel>());
    expect(cert.memberName, 'María López');
    expect(cert.churchName, 'IUMEC Central');
  });
}

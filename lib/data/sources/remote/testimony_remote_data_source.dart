import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/testimony.dart';
import '../../models/testimony_model.dart';

@lazySingleton
class TestimonyRemoteDataSource {
  final http.Client _client;
  const TestimonyRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/testimonies';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<TestimonyModel>> getTestimonies({
    required int memberId,
    bool mine = false,
    String? category,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        if (mine) 'mine': '1',
        if (category != null && category.isNotEmpty) 'category': category,
      };
      final uri = Uri.parse(_base).replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? const [];
        return data
            .whereType<Map<String, dynamic>>()
            .map(TestimonyModel.fromJson)
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar los testimonios.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<TestimonyModel> createTestimony(CreateTestimonyParams params) async {
    try {
      final response = await _client.post(
        Uri.parse(_base),
        headers: _headers,
        body: jsonEncode({
          'member_id': params.memberId,
          'title': params.title,
          'content': params.content,
          'category': params.category,
          'is_anonymous': params.isAnonymous,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return TestimonyModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      throw ServerFailure(
        'Error ${response.statusCode} al enviar el testimonio.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<TestimonyModel> toggleEncourage({
    required int testimonyId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$testimonyId/encourage'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return TestimonyModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      throw ServerFailure(
        'Error ${response.statusCode} al animar el testimonio.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

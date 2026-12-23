import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/news_model.dart';
import '../../models/news_page_model.dart';

@lazySingleton
class NewsRemoteDataSource {
  final http.Client _client;

  const NewsRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/news';

  static const _headers = {
    'Accept': 'application/vnd.api+json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<NewsPageModel> getNewsPaged({
    int? memberId,
    String? documentNumber,
    int page = 1,
    int perPage = 15,
    String? category,
    String? search,
    String? sortBy,
    String? sortOrder,
    bool saved = false,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'include': 'church,file',
      };

      if (memberId != null) {
        queryParams['member_id'] = memberId.toString();
      }
      if (documentNumber != null && documentNumber.isNotEmpty) {
        queryParams['document_number'] = documentNumber;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (saved) {
        queryParams['saved'] = '1';
      }
      if (sortBy != null && sortBy.isNotEmpty) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParams['sort_order'] = sortOrder;
      }

      final uri = Uri.parse(_base).replace(queryParameters: queryParams);
      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return NewsPageModel.fromJson(body);
      }

      if (response.statusCode == 404) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw NotFoundFailure(
          body['message'] as String? ?? 'No se encontraron noticias.',
        );
      }

      if (response.statusCode == 422) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = body['errors'] as Map<String, dynamic>? ?? {};
        final fieldErrors = errors.map(
          (k, v) => MapEntry(k, (v as List).map((e) => e.toString()).toList()),
        );
        final firstMsg = fieldErrors.values.isNotEmpty
            ? fieldErrors.values.first.first
            : (body['message'] as String? ?? 'Error de validación.');
        throw ValidationFailure(firstMsg, fieldErrors: fieldErrors);
      }

      if (response.statusCode == 403) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw ForbiddenFailure(
          body['message'] as String? ?? 'No tienes permiso para ver estas noticias.',
        );
      }

      throw ServerFailure('Error ${response.statusCode} al cargar las noticias.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<NewsModel> getNewsDetail({
    required int id,
    int? memberId,
    String? documentNumber,
  }) async {
    try {
      final queryParams = <String, String>{
        'include': 'church,file',
      };
      if (memberId != null) {
        queryParams['member_id'] = memberId.toString();
      }
      if (documentNumber != null && documentNumber.isNotEmpty) {
        queryParams['document_number'] = documentNumber;
      }

      final uri = Uri.parse('$_base/$id').replace(queryParameters: queryParams);
      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        final includedList = body['included'] as List<dynamic>? ?? [];

        final Map<String, dynamic> includedMap = {};
        for (final inc in includedList) {
          if (inc is Map<String, dynamic>) {
            final type = inc['type'] as String?;
            final itemId = inc['id']?.toString();
            if (type != null && itemId != null) {
              includedMap['${type}_$itemId'] = inc;
            }
          }
        }

        return NewsModel.fromJson(data, includedMap: includedMap);
      }

      if (response.statusCode == 404) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw NotFoundFailure(
          body['message'] as String? ?? 'No se encontró la noticia.',
        );
      }

      if (response.statusCode == 403) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw ForbiddenFailure(
          body['message'] as String? ?? 'No tienes permiso para ver esta noticia.',
        );
      }

      throw ServerFailure('Error ${response.statusCode} al cargar el detalle.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

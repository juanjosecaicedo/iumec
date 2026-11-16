import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/offering_model.dart';

@lazySingleton
class OfferingRemoteDataSource {
  final http.Client _client;
  const OfferingRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/offerings';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<OfferingCategoryModel>> getCategories({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/categories',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? const [];
        return data
            .whereType<Map<String, dynamic>>()
            .map(OfferingCategoryModel.fromJson)
            .toList();
      }
      _throwForStatus(response, 'cargar las categorías');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<OfferingCheckoutResultModel> createCheckout({
    required int memberId,
    required int categoryId,
    required double amount,
    String? notes,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/checkout'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          'income_category_id': categoryId,
          'amount': amount,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return OfferingCheckoutResultModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'iniciar el pago');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<CertificateRequestResultModel> requestCertificate({
    required int memberId,
    required int year,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/certificate-request'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId, 'year': year}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return CertificateRequestResultModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'solicitar el certificado');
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

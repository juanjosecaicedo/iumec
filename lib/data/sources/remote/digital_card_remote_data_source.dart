import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/member_card_model.dart';

@lazySingleton
class DigitalCardRemoteDataSource {
  final http.Client _client;
  const DigitalCardRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/digital-card';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<MemberCardModel> getDigitalCard({required int memberId}) async {
    try {
      final uri = Uri.parse(
        _base,
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return MemberCardModel.fromJson(data);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 429) {
        throw const TooManyRequestsFailure();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar el carnet digital.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

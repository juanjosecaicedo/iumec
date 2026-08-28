import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/member_statistics_model.dart';

@lazySingleton
class StatisticsRemoteDataSource {
  final http.Client _client;
  const StatisticsRemoteDataSource(this._client);

  Future<MemberStatisticsModel> getStatistics(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/statistics'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        final members = data['members'] as Map<String, dynamic>? ?? {};
        return MemberStatisticsModel.fromJson(members);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar las estadísticas',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

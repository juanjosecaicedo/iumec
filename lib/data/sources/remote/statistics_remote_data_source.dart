import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/system_statistics.dart';
import '../../models/member_statistics_model.dart';
import '../../models/system_statistics_model.dart';

@lazySingleton
class StatisticsRemoteDataSource {
  final http.Client _client;
  const StatisticsRemoteDataSource(this._client);

  Future<MemberStatisticsModel> getStatistics(String token) async {
    final full = await getSystemStatistics(token);
    return full.members as MemberStatisticsModel;
  }

  Future<SystemStatisticsModel> getSystemStatistics(
    String token, {
    int? churchId,
    int? year,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (churchId != null) queryParams['church_id'] = churchId.toString();
      if (year != null) queryParams['year'] = year.toString();

      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/statistics',
      ).replace(queryParameters: queryParams.isEmpty ? null : queryParams);

      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return SystemStatisticsModel.fromJson(data);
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

  Future<Map<String, AreaChartStatistics>> getAreaCharts(
    String token, {
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (churchId != null) queryParams['church_id'] = churchId.toString();
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (groupBy != null) queryParams['group_by'] = groupBy;

      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/statistics/area-charts',
      ).replace(queryParameters: queryParams.isEmpty ? null : queryParams);

      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return AreaChartStatisticsModel.mapFromJson(data);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar las gráficas de tendencia',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/member_birthday_model.dart';
import '../../models/spiritual_profile_model.dart';

@lazySingleton
class MemberCommunityRemoteDataSource {
  final http.Client _client;
  const MemberCommunityRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<SpiritualProfileModel> getSpiritualProfile({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/spiritual-profile',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return SpiritualProfileModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar el perfil espiritual.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<List<MemberBirthdayModel>> getBirthdays({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/birthdays',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? const [];
        return data
            .whereType<Map<String, dynamic>>()
            .map(MemberBirthdayModel.fromJson)
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar los cumpleaños.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

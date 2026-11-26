import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/member_sign_in.dart';
import '../../models/member_profile_model.dart';

@lazySingleton
class MemberAuthRemoteDataSource {
  final http.Client _client;
  const MemberAuthRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/auth';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<String> requestCode(String documentNumber) async {
    final data = await _post('request-code', {
      'document_number': documentNumber,
    });
    return data['challenge_id'] as String;
  }

  Future<MemberSignIn> verifyCode(String challengeId, String code) async {
    final data = await _post('verify-code', {
      'challenge_id': challengeId,
      'code': code,
      'device_name': 'IUMEC ${defaultTargetPlatform.name}',
    });
    final member = data['member'] as Map<String, dynamic>;
    return MemberSignIn(
      token: data['token'] as String,
      profile: MemberProfileModel.fromJson(
        member['attributes'] as Map<String, dynamic>,
      ),
    );
  }

  Future<void> logout() => _post('logout', const {});

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body,
  ) async {
    final http.Response response;
    try {
      response = await _client.post(
        Uri.parse('$_base/$path'),
        headers: _headers,
        body: jsonEncode(body),
      );
    } catch (_) {
      throw const NetworkFailure();
    }

    if (response.statusCode == 429) throw const TooManyRequestsFailure();

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        return json['data'] as Map<String, dynamic>? ?? const {};
      }
      throw ServerFailure(
        json['message'] as String? ?? 'Error ${response.statusCode}.',
      );
    } on FormatException {
      throw ServerFailure('Error ${response.statusCode}.');
    }
  }
}

import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/register_member_params.dart';

@lazySingleton
class MemberRemoteDataSource {
  final http.Client _client;
  const MemberRemoteDataSource(this._client);

  Future<void> registerMember(
    RegisterMemberParams params, {
    String? token,
  }) async {
    final body = _buildPayload(params);

    if (token != null && token.isNotEmpty) {
      final authResponse = await _postJson(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/members'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );
      if (authResponse.statusCode == 200 || authResponse.statusCode == 201) {
        return;
      }
      // Fall back to the public endpoint only when unauthenticated or lacking permission.
      if (authResponse.statusCode != 401 && authResponse.statusCode != 403) {
        throw ServerFailure(_extractErrorMessage(authResponse));
      }
    }

    final publicResponse = await _postJson(
      Uri.parse('${ApiConstants.baseUrl}/api/v1/public/member'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Public-Api-Key': ApiConstants.publicApiKey,
      },
      body: body,
    );

    if (publicResponse.statusCode != 200 && publicResponse.statusCode != 201) {
      throw ServerFailure(_extractErrorMessage(publicResponse));
    }
  }

  Map<String, dynamic> _buildPayload(RegisterMemberParams params) {
    final body = <String, dynamic>{
      'first_name': params.firstName,
      'last_name': params.lastName,
      'email': params.email,
      'made_decision': params.madeDecision,
      'baptized': params.baptized,
      'status': params.status,
    };

    if (params.phone != null) body['phone'] = params.phone;
    if (params.documentType != null) body['document_type'] = params.documentType;
    if (params.documentNumber != null) {
      body['document_number'] = params.documentNumber;
    }
    if (params.birthDate != null) body['birth_date'] = params.birthDate;
    if (params.gender != null) body['gender'] = params.gender;
    if (params.maritalStatus != null) {
      body['marital_status'] = params.maritalStatus;
    }
    if (params.address != null) body['address'] = params.address;
    if (params.churchId != null) body['church_id'] = params.churchId;
    if (params.membershipDate != null) {
      body['membership_date'] = params.membershipDate;
    }
    if (params.madeDecision && params.decisionDate != null) {
      body['decision_date'] = params.decisionDate;
    }
    if (params.baptized && params.baptismDate != null) {
      body['baptism_date'] = params.baptismDate;
    }
    if (params.skills.isNotEmpty) body['skills'] = params.skills;
    if (params.notes != null) body['notes'] = params.notes;
    return body;
  }

  Future<http.Response> _postJson(
    Uri uri, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    try {
      return await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  String _extractErrorMessage(http.Response response) {
    var msg = 'Error al registrar (${response.statusCode})';
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      msg =
          json['message'] as String? ?? json['errors']?.toString() ?? msg;
    } catch (_) {}
    return msg;
  }
}

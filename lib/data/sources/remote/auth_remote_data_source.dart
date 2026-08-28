import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/login_response_model.dart';
import '../../models/user_model.dart';

@lazySingleton
class AuthRemoteDataSource {
  final http.Client _client;
  const AuthRemoteDataSource(this._client);

  Future<LoginResponseModel> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/auth/login'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_name': deviceName,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return LoginResponseModel.fromJson(body);
      }

      String msg = 'Error al iniciar sesión (${response.statusCode})';
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        msg = json['message'] as String? ?? msg;
      } catch (_) {}

      if (response.statusCode == 401 || response.statusCode == 422) {
        throw ValidationFailure(msg);
      }
      throw ServerFailure(msg);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<UserModel> getMe(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/me'),
        headers: {
          'Accept': 'application/vnd.api+json, application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return UserModel.fromJson(data);
      }
      throw ServerFailure('Error ${response.statusCode} al obtener el usuario');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

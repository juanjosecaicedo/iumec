import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../../domain/entities/daily_verse_video.dart';
import '../../models/daily_verse_model.dart';

/// The endpoints a member reaches with the token of their daily verse
/// assignment: answer the invitation, upload the video and send the verse.
/// They are the same ones the web form uses, with the same validations.
@lazySingleton
class DailyVerseContentRemoteDataSource {
  final http.Client _client;

  const DailyVerseContentRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/daily-verse';
  static const _json = {'Accept': 'application/json', 'Content-Type': 'application/json'};

  Future<void> respond({required String token, required String decision, String? reason}) async {
    await _post('$_base/respond/$token', {
      'decision': decision,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }

  Future<DailyVerse> submit({required String token, required Map<String, dynamic> data}) async {
    final body = await _post('$_base/content/$token', data, timeout: 30);
    return DailyVerseModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Asks for a signed URL to upload the video straight to storage.
  Future<Map<String, dynamic>> presignVideo({
    required String token,
    required DailyVerseVideoFile file,
  }) async {
    final body = await _post('$_base/content/$token/presign-upload', {
      'extension': file.extension,
      'mime_type': file.mimeType,
      'size_bytes': file.sizeBytes,
    });
    return (body['data'] as Map<String, dynamic>?) ?? const {};
  }

  /// Uploads through the API when the storage has no signed URLs.
  Future<String> uploadThroughApi({required String token, required DailyVerseVideoFile file}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/content/$token/upload-video'))
      ..headers['Accept'] = 'application/json'
      ..files.add(http.MultipartFile('video', file.openRead(), file.sizeBytes, filename: file.name));
    try {
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(minutes: 10)),
      );
      final body = _check(response);
      return ((body['data'] as Map<String, dynamic>?)?['video_path'] as String?) ?? '';
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<Map<String, dynamic>> _post(String url, Map<String, dynamic> payload, {int timeout = 15}) async {
    try {
      final response = await _client
          .post(Uri.parse(url), headers: _json, body: jsonEncode(payload))
          .timeout(Duration(seconds: timeout));
      return _check(response);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  /// The server's own messages, by field for validation errors. A token that
  /// is invalid, used or revoked means the assignment is no longer the
  /// member's (reassigned, cancelled or expired).
  Map<String, dynamic> _check(http.Response response) {
    final body = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    final message = body['message']?.toString() ?? 'No se pudo completar la solicitud.';
    final code = body['error_code']?.toString() ?? '';
    if (code.startsWith('token_') || response.statusCode == 410) throw GoneFailure(message);
    if (response.statusCode == 422) {
      final raw = body['errors'];
      final fields = <String, List<String>>{
        if (raw is Map)
          for (final e in raw.entries) '${e.key}': [for (final m in (e.value as List? ?? const [])) '$m'],
      };
      throw ValidationFailure(message, fieldErrors: fields);
    }
    throw ServerFailure(message);
  }

  Map<String, dynamic> _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }
}

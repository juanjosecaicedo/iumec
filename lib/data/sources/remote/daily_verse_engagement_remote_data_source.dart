import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_verse_engagement.dart';
import '../../../domain/entities/my_daily_verse.dart';
import '../../models/daily_verse_engagement_model.dart';
import '../../models/my_daily_verse_model.dart';

/// Reactions, comments and "my publications" of the daily verse (public API).
@lazySingleton
class DailyVerseEngagementRemoteDataSource {
  final http.Client _client;

  const DailyVerseEngagementRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/daily-verses';
  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<DailyVerseEngagementSummary> getSummary(int verseId, DailyVerseViewer viewer) async {
    final body = await _send('GET', '/$verseId/reactions', query: viewer.toParams());
    return DailyVerseEngagementSummaryModel.fromJson(_data(body));
  }

  Future<DailyVerseEngagementSummary> setReaction(
    int verseId,
    DailyVerseViewer viewer,
    String? reaction,
  ) async {
    final payload = {...viewer.toParams(), if (reaction != null) 'reaction': reaction};
    final body = await _send(reaction == null ? 'DELETE' : 'PUT', '/$verseId/reactions', payload: payload);
    return DailyVerseEngagementSummaryModel.fromJson(_data(body));
  }

  Future<DailyVerseEngagementSummary> share(int verseId, DailyVerseViewer viewer) async {
    final body = await _send('POST', '/$verseId/shares', payload: viewer.toParams());
    return DailyVerseEngagementSummaryModel.fromJson(_data(body));
  }

  Future<DailyVerseCommentPage> getComments(int verseId, DailyVerseViewer viewer, int page) async {
    final query = {...viewer.toParams(), 'page': '$page', 'per_page': '20'};
    final body = await _send('GET', '/$verseId/comments', query: query);
    return DailyVerseCommentModel.pageFromJson(body);
  }

  Future<DailyVerseComment> addComment(
    int verseId,
    DailyVerseViewer viewer,
    String text,
    String? authorName,
  ) async {
    final payload = {
      ...viewer.toParams(),
      'body': text,
      if (authorName?.trim().isNotEmpty ?? false) 'author_name': authorName!.trim(),
    };
    final body = await _send('POST', '/$verseId/comments', payload: payload);
    return DailyVerseCommentModel.fromJson(_data(body));
  }

  Future<void> deleteComment(int verseId, int commentId, DailyVerseViewer viewer) =>
      _send('DELETE', '/$verseId/comments/$commentId', payload: viewer.toParams());

  Future<MyDailyVersesPage> getMine(int? memberId, String? documentNumber, int page) async {
    final query = {
      ...DailyVerseViewer(memberId: memberId, documentNumber: documentNumber).toParams(),
      'page': '$page',
    };
    return MyDailyVerseModel.pageFromJson(await _send('GET', '/mine', query: query));
  }

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      (body['data'] as Map<String, dynamic>?) ?? const {};

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? payload,
  }) async {
    final http.Response response;
    try {
      final request = http.Request(method, Uri.parse('$_base$path').replace(queryParameters: query))
        ..headers.addAll(_headers);
      if (payload != null) request.body = jsonEncode(payload);
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 15)),
      );
    } catch (_) {
      throw const NetworkFailure();
    }
    final body = _decode(response.body);
    final message = body['message'] as String?;
    final code = response.statusCode;
    if (code >= 200 && code < 300) return body;
    if (code == 403) throw ForbiddenFailure(message ?? 'No tienes permiso para realizar esta acción.');
    if (code == 404) throw NotFoundFailure(message ?? 'No encontrado.');
    if (code == 422) throw ValidationFailure(message ?? 'Datos inválidos.');
    if (code == 429) throw const TooManyRequestsFailure();
    throw ServerFailure(message ?? 'Error $code.');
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

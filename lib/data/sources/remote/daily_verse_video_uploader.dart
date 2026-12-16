import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_verse_video.dart';
import 'daily_verse_content_remote_data_source.dart';

/// Uploads the daily verse video the way the web does: a signed URL first,
/// straight to storage, reporting progress; through the API only when the
/// storage cannot sign URLs.
@lazySingleton
class DailyVerseVideoUploader {
  final http.Client _client;
  final DailyVerseContentRemoteDataSource _content;

  const DailyVerseVideoUploader(this._client, this._content);

  Future<DailyVerseUploadedVideo> upload({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  }) async {
    String path;
    try {
      final presign = await _content.presignVideo(token: token, file: file);
      final url = presign['upload_url']?.toString();
      path = presign['path']?.toString() ?? '';
      if (url == null || url.isEmpty || path.isEmpty) throw const ServerFailure('presign');
      final headers = {
        for (final e in ((presign['headers'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
      };
      await _put(Uri.parse(url), headers, file, onProgress);
    } on GoneFailure {
      rethrow;
    } on ValidationFailure {
      rethrow;
    } catch (_) {
      // Storage without signed URLs, or the direct upload failed.
      onProgress(0.05);
      path = await _content.uploadThroughApi(token: token, file: file);
    }
    onProgress(1);
    return DailyVerseUploadedVideo(
      path: path,
      originalName: file.name,
      mimeType: file.mimeType,
      sizeBytes: file.sizeBytes,
      durationSeconds: file.durationSeconds,
    );
  }

  Future<void> _put(Uri url, Map<String, String> headers, DailyVerseVideoFile file, void Function(double) onProgress) async {
    final request = http.StreamedRequest('PUT', url)
      ..headers.addAll({'Content-Type': file.mimeType, ...headers})
      ..contentLength = file.sizeBytes;
    var sent = 0;
    file.openRead().listen(
      (chunk) {
        sent += chunk.length;
        request.sink.add(chunk);
        onProgress(file.sizeBytes == 0 ? 1 : (sent / file.sizeBytes).clamp(0, 0.99));
      },
      onDone: request.sink.close,
      onError: request.sink.addError,
      cancelOnError: true,
    );
    final response = await _client.send(request).timeout(const Duration(minutes: 15));
    await response.stream.drain<void>();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerFailure('upload ${response.statusCode}');
    }
  }
}

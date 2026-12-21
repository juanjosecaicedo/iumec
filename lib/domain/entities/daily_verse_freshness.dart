import 'daily_verse.dart';

/// How long a daily verse response can be reused on this device before the
/// app asks the server again. The goal is to call the API (and download the
/// thumbnail from S3) only when something new can actually exist:
///
/// - **A new day** always brings a new verse: the response is valid until the
///   next local midnight at most.
/// - **No published verse yet** (`last_published`, `fallback_library`,
///   `none`): a member may still upload today's verse, so it is checked again
///   every [pendingVerseRecheck].
/// - **Signed media links**: the video and thumbnail URLs are S3 links signed
///   for a limited time (`X-Amz-Date` + `X-Amz-Expires`). The response is
///   renewed [mediaExpiryMargin] before the first one expires, so the cached
///   copy never shows a broken thumbnail or video.
///
/// A push about the verse or a pull to refresh always skips this and asks
/// the server.
extension DailyVerseFreshness on DailyVerseToday {
  static const Duration pendingVerseRecheck = Duration(minutes: 30);
  static const Duration mediaExpiryMargin = Duration(minutes: 15);

  /// Sources whose content cannot change before tomorrow.
  static const Set<String> _finalSources = {'scheduled', 'opted_out'};

  /// The moment this response stops being reusable; null when it was built
  /// in memory (no [DailyVerseToday.fetchedAt]), which never expires.
  DateTime? get freshUntil {
    final fetched = fetchedAt?.toLocal();
    if (fetched == null) return null;

    var until = DateTime(fetched.year, fetched.month, fetched.day + 1);
    if (enabled && !_finalSources.contains(source)) {
      until = _earliest(until, fetched.add(pendingVerseRecheck));
    }
    for (final url in [verse?.videoUrl, verse?.thumbnailUrl]) {
      final expiry = signedUrlExpiry(url);
      if (expiry != null) {
        until = _earliest(until, expiry.subtract(mediaExpiryMargin));
      }
    }
    return until;
  }

  bool isFreshAt(DateTime now) {
    final until = freshUntil;
    return until == null || now.isBefore(until);
  }

  /// Whether this response was fetched on the same local day as [now]
  /// (still worth showing when the network fails).
  bool isFromSameDayAs(DateTime now) {
    final fetched = fetchedAt?.toLocal();
    if (fetched == null) return true;
    final local = now.toLocal();
    return fetched.year == local.year &&
        fetched.month == local.month &&
        fetched.day == local.day;
  }
}

/// Expiry of an S3 presigned URL, or null if [url] is not signed.
DateTime? signedUrlExpiry(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final query = Uri.tryParse(url)?.queryParameters;
  final signedAt = DateTime.tryParse(query?['X-Amz-Date'] ?? '');
  final seconds = int.tryParse(query?['X-Amz-Expires'] ?? '');
  if (signedAt == null || seconds == null) return null;
  return signedAt.add(Duration(seconds: seconds));
}

DateTime _earliest(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

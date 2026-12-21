/// Cache key for a media file served through a signed link (S3 presigned
/// URL): scheme, host and path only. The same file keeps the same key even
/// though its signature (`X-Amz-*` query) changes on every API response, so
/// it is downloaded once instead of on every app launch.
String stableMediaCacheKey(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme || uri.path.isEmpty) return url;
  return '${uri.scheme}://${uri.host}${uri.path}';
}

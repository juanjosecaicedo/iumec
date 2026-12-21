import 'dart:typed_data';

/// Keeps member pictures on the device so they show without waiting.
abstract class MemberAvatarCache {
  /// After a member changes their picture: drops [previousUrl] and stores
  /// [currentUrl], from [bytes] when the app already has them (an upload).
  Future<void> replace({String? previousUrl, String? currentUrl, Uint8List? bytes});

  /// Downloads [urls] in the background if they are not cached yet.
  Future<void> warm(Iterable<String> urls);
}

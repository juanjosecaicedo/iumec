import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// The member's session token, kept apart from the staff token and encrypted
/// by the platform.
@lazySingleton
class MemberTokenStorage {
  static const _key = 'member_auth_token';
  static const _storage = FlutterSecureStorage();

  final _rejections = StreamController<void>.broadcast();

  /// Fires when the server stops accepting the stored token.
  Stream<void> get rejections => _rejections.stream;

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      // Unreadable storage (e.g. a restored backup) means signing in again.
      return null;
    }
  }

  Future<void> save(String token) => _storage.write(key: _key, value: token);

  Future<void> clear() => _storage.delete(key: _key);

  /// Forgets [token] after a 401, unless a newer sign-in replaced it.
  Future<void> reject(String token) async {
    if (await read() != token) return;
    await clear();
    _rejections.add(null);
  }
}

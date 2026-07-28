import 'package:flutter/foundation.dart';

enum SessionStatus { idle, loading, identified, error }

/// Contract shared by every "identify a member by document number" session
/// provider (appointments, attendance, ...), so screens like
/// [DocumentLookupScreen] can stay generic instead of depending on a
/// specific feature's provider.
abstract class MemberLookupSession extends ChangeNotifier {
  SessionStatus get status;
  String? get error;
  bool get isIdentified;
  bool get initialized;

  Future<void> init();
  Future<void> lookup(String documentNumber);
  Future<void> clearSession();
}

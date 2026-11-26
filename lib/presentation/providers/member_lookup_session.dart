import 'package:flutter/foundation.dart';

enum SessionStatus { idle, loading, awaitingCode, identified, error }

/// Contract shared by the member session providers (appointments, attendance,
/// ...), so screens like [DocumentLookupScreen] can stay generic instead of
/// depending on a specific feature's provider.
///
/// Signing in takes two steps: [lookup] asks for a code to be emailed and
/// [verifyCode] exchanges it for a session.
abstract class MemberLookupSession extends ChangeNotifier {
  SessionStatus get status;
  String? get error;
  bool get isIdentified;
  bool get initialized;

  /// Document waiting for its code, or null outside the code step.
  String? get codeRequestedFor;

  Future<void> init();
  Future<void> lookup(String documentNumber);
  Future<void> verifyCode(String code);
  void cancelCode();
  Future<void> clearSession();
}

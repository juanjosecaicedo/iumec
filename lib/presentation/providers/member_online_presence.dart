import 'dart:async';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/watch_member_online_usecase.dart';

/// Keeps the signed-in member "online" for their contacts while the app is
/// open, as in WhatsApp; follows sign in and sign out.
@lazySingleton
class MemberOnlinePresence {
  final WatchMemberOnlineUseCase _online;
  MemberOnlinePresence(this._online);

  int? _memberId;
  StreamSubscription<void>? _sub;

  void sync(int? memberId) {
    if (memberId == _memberId) return;
    _memberId = memberId;
    _sub?.cancel();
    _sub = memberId == null
        ? null
        : _online.stayOnline(memberId).listen((_) {}, onError: (_) {});
  }

  void dispose() => sync(null);
}

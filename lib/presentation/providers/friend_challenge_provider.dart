import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/friend_challenge.dart';
import '../../domain/usecases/friend_challenge_usecases.dart';
import 'loadable.dart';
import 'safe_notifier_mixin.dart';

/// Friend challenges: the member's list, the challenge on screen and the
/// actions on it (create, invite, answer, nudge, report, rematch).
@lazySingleton
class FriendChallengeProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetFriendChallengesUseCase _get;
  final ManageFriendChallengeUseCase _manage;
  final FriendChallengeSocialUseCase _social;

  FriendChallengeProvider(this._get, this._manage, this._social);

  final Loadable<FriendChallengeList> list = Loadable();
  final Loadable<FriendChallengeDetail> detail = Loadable();
  int? _id;
  bool busy = false;
  String? actionError;

  Future<void> loadList({bool silent = false}) =>
      list.run(_get.call, fallbackError: 'No pudimos cargar tus retos.', notify: notifyListeners, silent: silent);

  /// Loads [id]; another challenge first clears what was on screen.
  Future<void> load(int id, {bool silent = false}) {
    if (_id != id) {
      _id = id;
      detail.value = null;
    }
    return detail.run(() => _get.detail(id), fallbackError: 'No pudimos cargar el reto.', notify: notifyListeners, silent: silent);
  }

  Future<List<FriendCandidate>> search(String q, {bool network = false}) async {
    if (q.trim().length < 2) return const [];
    try {
      return await _social.search(q.trim(), challengeId: _id, network: network);
    } catch (_) {
      return const [];
    }
  }

  /// Creates the challenge and sends the first invitations; it becomes the one on screen.
  Future<FriendChallengeDetail?> create(FriendChallengeDraft draft, List<int> members, List<int> captains) async {
    FriendChallengeDetail? created;
    await _act(() async {
      created = await _manage.create(draft, members, captains);
      _id = created!.summary.id;
      detail.value = created;
    });
    if (created != null) loadList(silent: true);
    return created;
  }

  Future<bool> invite(List<int> members, {bool asCaptains = false}) =>
      _act(() async => detail.value = await _manage.invite(_id!, members, asCaptains: asCaptains));

  Future<bool> respond({required bool accept, String? teamName}) => _act(() async {
        final updated = await _manage.respond(_id!, accept: accept, teamName: teamName);
        if (updated != null) detail.value = updated;
        loadList(silent: true);
      });

  Future<bool> leave() => _act(() async {
        await _manage.leave(_id!);
        loadList(silent: true);
      });

  Future<bool> nudge(int memberId) => _act(() async => detail.value = await _social.nudge(_id!, memberId));

  Future<bool> report({int? teamId}) => _act(() => _social.report(_id!, teamId: teamId));

  Future<FriendChallengeDetail?> rematch() async {
    FriendChallengeDetail? created;
    await _act(() async {
      created = await _manage.rematch(_id!);
      _id = created!.summary.id;
      detail.value = created;
    });
    return created;
  }

  Future<bool> _act(Future<void> Function() run) async {
    if (busy) return false;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      await run();
      return true;
    } on Failure catch (f) {
      actionError = f.message;
      return false;
    } catch (_) {
      actionError = 'No pudimos completar la acción. Inténtalo de nuevo.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

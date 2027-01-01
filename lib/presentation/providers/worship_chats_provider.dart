import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_chat_conversation.dart';
import '../../domain/usecases/delete_worship_chat_usecase.dart';
import '../../domain/usecases/get_worship_chats_usecase.dart';
import '../../domain/usecases/watch_chat_inbox_usecase.dart';
import 'safe_notifier_mixin.dart';

@lazySingleton
class WorshipChatsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipChatsUseCase _getChats;
  final WatchChatInboxUseCase _inbox;
  final DeleteWorshipChatUseCase? _delete;
  WorshipChatsProvider(this._getChats, this._inbox, [this._delete]);

  StreamSubscription<void>? _live;
  Timer? _liveReload;
  int _watchers = 0;

  /// Reloads the list as soon as a message reaches any chat of [memberId].
  /// Call [stopLive] as many times as this.
  void goLive(int? memberId) {
    _watchers++;
    if (memberId == null || memberId == 0 || _live != null) return;
    _live = _inbox(memberId).listen((_) {
      _liveReload?.cancel();
      _liveReload = Timer(
        const Duration(milliseconds: 400),
        () => load(silent: true),
      );
    }, onError: (_) {});
  }

  void stopLive() {
    if (_watchers > 0) _watchers--;
    if (_watchers > 0) return;
    _liveReload?.cancel();
    _live?.cancel();
    _live = null;
  }

  List<WorshipChatConversation> _items = [];
  bool _loading = false;
  String? _error;
  int _generation = 0;

  List<WorshipChatConversation> get items => _items;

  /// Messages not read yet in all the member's chats, for the bottom bar.
  int get totalUnread => _items.fold(0, (sum, c) => sum + c.unreadCount);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load({bool silent = false}) async {
    if (_loading) return;
    final gen = _generation;
    _loading = !silent;
    _error = null;
    if (!silent) notifyListeners();
    try {
      final items = await _getChats();
      if (gen != _generation) return;
      _items = items;
    } on Failure catch (f) {
      if (gen == _generation) _error = f.message;
    } catch (_) {
      if (gen == _generation) _error = 'No se pudieron cargar los chats.';
    } finally {
      if (gen == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Deletes the chats [ids] for the member: they leave the list at once,
  /// and those the server refuses come back. Returns the error to show, or null.
  Future<String?> deleteAll(List<int> ids) async {
    final delete = _delete;
    if (delete == null) return 'No se pudo eliminar el chat.';
    final before = _items;
    _items = [for (final c in _items) if (!ids.contains(c.id)) c];
    notifyListeners();
    final failed = <int>{};
    String? error;
    for (final id in ids) {
      try {
        await delete(id);
      } on Failure catch (f) {
        failed.add(id);
        error = f.message;
      } catch (_) {
        failed.add(id);
        error = 'No se pudo eliminar el chat.';
      }
    }
    if (failed.isNotEmpty) {
      final back = before.where((c) => failed.contains(c.id)).toList();
      _items = [..._items, ...back]..sort((a, b) => before.indexOf(a).compareTo(before.indexOf(b)));
      notifyListeners();
    }
    return error;
  }

  void reset() {
    _watchers = 1;
    stopLive();
    _generation++;
    _items = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

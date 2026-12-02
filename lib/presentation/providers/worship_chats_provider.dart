import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_chat_conversation.dart';
import '../../domain/usecases/get_worship_chats_usecase.dart';
import 'safe_notifier_mixin.dart';

@lazySingleton
class WorshipChatsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipChatsUseCase _getChats;
  WorshipChatsProvider(this._getChats);

  List<WorshipChatConversation> _items = [];
  bool _loading = false;
  String? _error;
  int _generation = 0;

  List<WorshipChatConversation> get items => _items;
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

  void reset() {
    _generation++;
    _items = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

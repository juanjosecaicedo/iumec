import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_chat_message.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/usecases/delete_worship_chat_message_usecase.dart';
import '../../domain/usecases/get_worship_chat_messages_usecase.dart';
import '../../domain/usecases/mark_worship_chat_read_usecase.dart';
import '../../domain/usecases/send_worship_chat_message_usecase.dart';
import 'safe_notifier_mixin.dart';

/// State of ONE conversation: build one per screen, never share it.
@injectable
class WorshipConversationProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final GetWorshipChatMessagesUseCase _getMessages;
  final SendWorshipChatMessageUseCase _send;
  final MarkWorshipChatReadUseCase _markRead;
  final DeleteWorshipChatMessageUseCase _delete;
  WorshipConversationProvider(
    this._getMessages,
    this._send,
    this._markRead,
    this._delete,
  );

  int _conversationId = 0;
  int _localId = 0;
  List<WorshipChatMessage> _messages = []; // oldest first
  bool _loading = false;
  bool _loadingOlder = false;
  bool _hasMore = false;
  String? _error;
  String? _sendError;

  int get conversationId => _conversationId;
  List<WorshipChatMessage> get messages => _messages;
  bool get loading => _loading;
  bool get loadingOlder => _loadingOlder;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String? get sendError => _sendError;

  Future<void> open(int conversationId) async {
    _conversationId = conversationId;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _getMessages(conversationId);
      _messages = page.items.reversed.toList();
      _hasMore = page.hasMore;
      _markReadQuietly();
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudieron cargar los mensajes.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  int? get _oldestServerId {
    for (final m in _messages) {
      if (m.id > 0) return m.id;
    }
    return null;
  }

  Future<void> loadOlder() async {
    final before = _oldestServerId;
    if (_loadingOlder || !_hasMore || before == null) return;
    _loadingOlder = true;
    notifyListeners();
    try {
      final page = await _getMessages(_conversationId, beforeId: before);
      _messages = [...page.items.reversed, ..._messages];
      _hasMore = page.hasMore;
    } catch (_) {
      // The next scroll retries.
    } finally {
      _loadingOlder = false;
      notifyListeners();
    }
  }

  /// Polling: pulls the newest page, appends what is not here yet and shows
  /// as deleted what others deleted meanwhile.
  Future<void> poll() async {
    if (_loading || _conversationId == 0) return;
    try {
      final page = await _getMessages(_conversationId);
      final known = {for (final m in _messages) m.id};
      final fresh = page.items.reversed
          .where((m) => !known.contains(m.id))
          .toList();
      final deleted = page.items
          .where((m) => m.isDeleted && known.contains(m.id))
          .map((m) => m.id)
          .where((id) => _messages.any((m) => m.id == id && !m.isDeleted))
          .toSet();
      if (fresh.isEmpty && deleted.isEmpty) return;
      for (final id in deleted) {
        _markDeleted(id);
      }
      if (fresh.isNotEmpty) {
        final pending = _messages.where((m) => m.id < 0).toList();
        _messages = [..._messages.where((m) => m.id > 0), ...fresh, ...pending];
        _markReadQuietly();
      }
      notifyListeners();
    } on ForbiddenFailure {
      // Taken out of the team or the service: nothing stays on screen.
      _messages = [];
      _error = 'Ya no tienes acceso a este chat.';
      notifyListeners();
    } catch (_) {
      // Silent: the next tick tries again.
    }
  }

  Future<void> send(
    String text, {
    required int memberId,
    required String name,
    List<WorshipUpload> files = const [],
  }) async {
    final body = text.trim();
    if (body.isEmpty && files.isEmpty) return;
    final local = WorshipChatMessage(
      id: -(++_localId),
      senderType: 'member',
      senderId: memberId,
      senderName: name,
      body: body,
      hasAttachment: files.isNotEmpty,
      createdAt: DateTime.now(),
      status: WorshipChatMessageStatus.sending,
      pendingFiles: files,
    );
    _messages = [..._messages, local];
    notifyListeners();
    await _deliver(local);
  }

  Future<void> retry(WorshipChatMessage failed) {
    if (failed.status != WorshipChatMessageStatus.failed) return Future.value();
    _replace(failed.id, failed.withStatus(WorshipChatMessageStatus.sending));
    return _deliver(failed);
  }

  Future<void> _deliver(WorshipChatMessage local) async {
    _sendError = null;
    try {
      final sent = await _send(
        _conversationId,
        local.body,
        files: local.pendingFiles,
      );
      final exists = _messages.any((m) => m.id == sent.id);
      if (exists) {
        _messages = _messages.where((m) => m.id != local.id).toList();
        notifyListeners();
      } else {
        _replace(local.id, sent);
      }
    } on Failure catch (f) {
      _sendError = f.message;
      _replace(local.id, local.withStatus(WorshipChatMessageStatus.failed));
    } catch (_) {
      _replace(local.id, local.withStatus(WorshipChatMessageStatus.failed));
    }
  }

  /// Returns what went wrong, or null once it is gone.
  Future<String?> delete(
    WorshipChatMessage message, {
    required bool forEveryone,
  }) async {
    try {
      await _delete(_conversationId, message.id, forEveryone: forEveryone);
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo eliminar el mensaje.';
    }
    if (forEveryone) {
      _markDeleted(message.id);
    } else {
      _messages = _messages.where((m) => m.id != message.id).toList();
    }
    notifyListeners();
    return null;
  }

  /// Leaves the notice and marks the quotes of it as deleted.
  void _markDeleted(int id) {
    _messages = [
      for (final m in _messages)
        m.id == id
            ? m.asDeleted()
            : m.quote?.id == id
            ? m.withQuoteDeleted()
            : m,
    ];
  }

  void _replace(int id, WorshipChatMessage message) {
    _messages = [for (final m in _messages) m.id == id ? message : m];
    notifyListeners();
  }

  void _markReadQuietly() => _markRead(_conversationId).catchError((_) {});
}

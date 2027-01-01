import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_mention.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/chat_poll.dart';
import '../../domain/entities/chat_reaction.dart';
import '../../domain/entities/chat_realtime.dart';
import '../../domain/entities/chat_sticker.dart';
import '../../domain/entities/worship_chat_message.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/usecases/chat_polls_usecase.dart';
import '../../domain/usecases/delete_worship_chat_message_usecase.dart';
import '../../domain/usecases/edit_worship_chat_message_usecase.dart';
import '../../domain/usecases/react_to_worship_chat_message_usecase.dart';
import '../../domain/usecases/get_worship_chat_messages_usecase.dart';
import '../../domain/usecases/mark_worship_chat_read_usecase.dart';
import '../../domain/usecases/send_chat_typing_usecase.dart';
import '../../domain/usecases/send_worship_chat_message_usecase.dart';
import '../../domain/usecases/watch_chat_conversation_usecase.dart';
import 'safe_notifier_mixin.dart';

/// State of ONE conversation: build one per screen, never share it.
@injectable
class WorshipConversationProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final GetWorshipChatMessagesUseCase _getMessages;
  final SendWorshipChatMessageUseCase _send;
  final MarkWorshipChatReadUseCase _markRead;
  final DeleteWorshipChatMessageUseCase _delete;
  final WatchChatConversationUseCase _watch;
  final SendChatTypingUseCase _sendTyping;
  final EditWorshipChatMessageUseCase _edit;
  final ReactToWorshipChatMessageUseCase? _react;
  final ChatPollsUseCase? _polls;
  WorshipConversationProvider(
    this._getMessages,
    this._send,
    this._markRead,
    this._delete,
    this._watch,
    this._sendTyping,
    this._edit, [
    this._react,
    this._polls,
  ]);

  static const typingFor = Duration(seconds: 6);

  int _conversationId = 0;
  int _localId = 0;
  List<WorshipChatMessage> _messages = []; // oldest first
  bool _loading = false;
  bool _loadingOlder = false;
  bool _hasMore = false;
  String? _error;
  String? _sendError;
  StreamSubscription<ChatLiveEvent>? _live;
  final Map<String, String?> _typers = {};
  final Map<String, Timer> _typerTimers = {};
  bool _polling = false;
  bool _pollAgain = false;
  WorshipChatMessage? _editing;
  WorshipChatMessage? _replyingTo;
  ChatPins _pins = ChatPins.none;

  /// The messages pinned at the top of the chat and whether the member may pin.
  ChatPins get pins => _pins;

  int get conversationId => _conversationId;
  List<WorshipChatMessage> get messages => _messages;
  bool get loading => _loading;
  bool get loadingOlder => _loadingOlder;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String? get sendError => _sendError;

  /// The message the next one answers, quoted over the message bar.
  WorshipChatMessage? get replyingTo => _replyingTo;

  /// Answers [message]: one either answers or edits, never both.
  void startReply(WorshipChatMessage message) {
    if (message.isDeleted || message.isSystem || message.id < 0) return;
    _editing = null;
    _replyingTo = message;
    notifyListeners();
  }

  void cancelReply() {
    if (_replyingTo == null) return;
    _replyingTo = null;
    notifyListeners();
  }

  /// The message whose text the member is changing in the message bar.
  WorshipChatMessage? get editing => _editing;

  /// Who is writing now (a name, or null when the name is unknown).
  List<String?> get typers => _typers.values.toList();

  Future<void> open(int conversationId) async {
    _conversationId = conversationId;
    _live?.cancel();
    _live = _watch(conversationId).listen(_onLive, onError: (_) {});
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _getMessages(conversationId);
      _messages = page.items.reversed.toList();
      _hasMore = page.hasMore;
      _markReadQuietly();
      unawaited(loadPins());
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

  /// Brings every message from [id] on, to show a quoted message that is not
  /// loaded yet. Returns whether it is here now.
  Future<bool> loadUntil(int id) async {
    if (_messages.any((m) => m.id == id)) return true;
    final before = _oldestServerId;
    if (before == null || id >= before) return false;
    try {
      final page = await _getMessages(
        _conversationId,
        beforeId: before,
        fromId: id,
      );
      _messages = [...page.items.reversed, ..._messages];
      notifyListeners();
    } catch (_) {
      return false;
    }
    return _messages.any((m) => m.id == id);
  }

  /// Pulls the newest page, appends what is not here yet and shows as deleted
  /// what others deleted meanwhile. Called by the WebSocket's events, push
  /// notifications and the app coming back to the front, never on a timer.
  Future<void> poll() async {
    if (_loading || _conversationId == 0) return;
    if (_polling) {
      _pollAgain = true;
      return;
    }
    _polling = true;
    try {
      await _pull();
    } finally {
      _polling = false;
      if (_pollAgain) {
        _pollAgain = false;
        unawaited(poll());
      }
    }
  }

  Future<void> _pull() async {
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
      final mine = {for (final m in _messages) m.id: m};
      final edited = page.items.where((m) {
        final here = mine[m.id];
        return here != null &&
            !m.isDeleted &&
            m.editedAt != null &&
            (m.body != here.body || m.editedAt != here.editedAt);
      }).toList();
      final reacted = page.items.where((m) {
        final here = mine[m.id];
        return here != null && !m.isDeleted && _key(m.reactions) != _key(here.reactions);
      }).toList();
      for (final m in reacted) {
        _setReactions(m.id, m.reactions);
      }
      final voted = page.items.where((m) {
        final here = mine[m.id];
        return here != null && m.poll != null && m.poll!.key != here.poll?.key;
      }).toList();
      for (final m in voted) {
        _setPoll(m.id, m.poll!);
      }
      if (fresh.isEmpty && deleted.isEmpty && edited.isEmpty) {
        if (reacted.isNotEmpty || voted.isNotEmpty) notifyListeners();
        return;
      }
      for (final id in deleted) {
        _markDeleted(id);
      }
      for (final m in edited) {
        _applyEdit(m.id, m.body, m.editedAt!, m.mentions);
      }
      if (fresh.isNotEmpty) {
        final pending = _messages.where((m) => m.id < 0).toList();
        _messages = [..._messages.where((m) => m.id > 0), ...fresh, ...pending];
        for (final m in fresh) {
          _stopTyping('${m.senderType == 'member' ? 'm' : 'u'}${m.senderId}');
        }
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

  void _onLive(ChatLiveEvent event) {
    switch (event) {
      case ChatChanged():
        poll();
      case final ChatReacted r:
        _setReactions(r.messageId, r.reactions);
        notifyListeners();
      case final ChatPollChanged p:
        _setPoll(p.messageId, p.poll);
        notifyListeners();
      case final ChatPinsChanged p:
        _pins = _pins.withPinned(p.pinned);
        poll();
        notifyListeners();
      case final ChatTyping t when t.typing:
        _typerTimers[t.who]?.cancel();
        _typerTimers[t.who] = Timer(typingFor, () {
          _stopTyping(t.who);
          notifyListeners();
        });
        _typers[t.who] = t.name;
        notifyListeners();
      case final ChatTyping t:
        _stopTyping(t.who);
        notifyListeners();
    }
  }

  void _stopTyping(String who) {
    _typerTimers.remove(who)?.cancel();
    _typers.remove(who);
  }

  /// Tells the others whether the member is writing.
  void typing(bool on, {required int memberId, required String name}) {
    if (_conversationId == 0) return;
    _sendTyping(_conversationId, memberId: memberId, name: name, typing: on);
  }

  @override
  void dispose() {
    _live?.cancel();
    for (final t in _typerTimers.values) {
      t.cancel();
    }
    super.dispose();
  }

  List<ChatMention>? _mentionable;
  int _mentionableOf = 0;

  /// Who can be mentioned with @ here, asked once per chat; empty in a chat
  /// between two or when it cannot be read.
  Future<List<ChatMention>> mentionable() async {
    final id = _conversationId;
    if (id == 0) return const [];
    if (_mentionableOf == id && _mentionable != null) return _mentionable!;
    try {
      final people = await _send.mentionable(id);
      if (id == _conversationId) {
        _mentionable = people;
        _mentionableOf = id;
      }
      return people;
    } catch (_) {
      return const [];
    }
  }

  Future<void> send(
    String text, {
    required int memberId,
    required String name,
    List<WorshipUpload> files = const [],
    List<ChatMention> mentions = const [],
  }) async {
    final body = text.trim();
    if (body.isEmpty && files.isEmpty) return;
    final reply = _replyingTo;
    _replyingTo = null;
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
      mentions: keptChatMentions(body, mentions),
      quote: reply == null ? null : WorshipChatQuote(
        id: reply.id,
        senderName: reply.senderName,
        body: reply.body,
        stickerUrl: reply.sticker?.url,
      ),
    );
    _messages = [..._messages, local];
    notifyListeners();
    await _deliver(local);
  }

  /// Sends a sticker on its own, answering what is quoted, if anything.
  Future<void> sendSticker(
    ChatSticker sticker, {
    required int memberId,
    required String name,
  }) async {
    final reply = _replyingTo;
    _replyingTo = null;
    final local = WorshipChatMessage(
      id: -(++_localId),
      senderType: 'member',
      senderId: memberId,
      senderName: name,
      body: '',
      hasAttachment: false,
      createdAt: DateTime.now(),
      status: WorshipChatMessageStatus.sending,
      sticker: sticker,
      quote: reply == null
          ? null
          : WorshipChatQuote(
              id: reply.id,
              senderName: reply.senderName,
              body: reply.body,
              stickerUrl: reply.sticker?.url,
            ),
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
        replyToId: local.quote?.id,
        stickerId: local.sticker?.id,
        mentions: local.mentions,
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

  void startEdit(WorshipChatMessage message) {
    if (!message.editableAt(DateTime.now())) return;
    _replyingTo = null;
    _editing = message;
    notifyListeners();
  }

  void cancelEdit() {
    if (_editing == null) return;
    _editing = null;
    notifyListeners();
  }

  /// Saves the new text of [editing]: shown at once, put back if the API
  /// refuses. Returns what went wrong, or null.
  Future<String?> saveEdit(String text, {List<ChatMention> mentions = const []}) async {
    final original = _editing;
    final body = text.trim();
    if (original == null) return null;
    if (body.isEmpty) return 'El mensaje no puede quedar vacío.';
    _editing = null;
    if (body == original.body) {
      notifyListeners();
      return null;
    }
    final kept = keptChatMentions(body, mentions);
    _applyEdit(original.id, body, DateTime.now(), kept);
    notifyListeners();
    try {
      final saved = await _edit(_conversationId, original.id, body, mentions: kept);
      _applyEdit(original.id, saved.body, saved.editedAt ?? DateTime.now(), saved.mentions);
      notifyListeners();
      return null;
    } on Failure catch (f) {
      _restore(original);
      return f.message;
    } catch (_) {
      _restore(original);
      return 'No se pudo editar el mensaje.';
    }
  }

  void _restore(WorshipChatMessage original) {
    _messages = [
      for (final m in _messages)
        m.id == original.id
            ? original
            : m.quote?.id == original.id
            ? m.withQuoteBody(original.body)
            : m,
    ];
    notifyListeners();
  }

  /// The new text, on the message and on the quotes of it.
  void _applyEdit(int id, String body, DateTime at, [List<ChatMention>? mentions]) {
    _messages = [
      for (final m in _messages)
        m.id == id
            ? m.edited(body, at, mentions)
            : m.quote?.id == id
            ? m.withQuoteBody(body)
            : m,
    ];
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

  /// Puts, changes or takes back (null) the member's emoji: shown at once,
  /// put back if the API refuses. Tapping one's own emoji again takes it back.
  /// Returns what went wrong, or null.
  Future<String?> react(
    WorshipChatMessage message,
    String? emoji, {
    required int memberId,
    required String name,
  }) async {
    final react = _react;
    if (react == null || message.id < 0 || message.isDeleted) return null;
    final value = emoji == message.reactionOf(memberId) ? null : emoji;
    final before = message.reactions;
    final others = before.where((r) => !r.isBy(memberId)).toList();
    _setReactions(message.id, [
      ...others,
      if (value != null)
        ChatReaction(emoji: value, senderType: 'member', senderId: memberId, name: name),
    ]);
    notifyListeners();
    try {
      _setReactions(message.id, await react(_conversationId, message.id, value));
      notifyListeners();
      return null;
    } on Failure catch (f) {
      _setReactions(message.id, before);
      notifyListeners();
      return f.message;
    } catch (_) {
      _setReactions(message.id, before);
      notifyListeners();
      return 'No se pudo guardar la reacción.';
    }
  }

  /// Reads the pinned messages; quietly keeps the last ones if it fails.
  Future<void> loadPins() async {
    final polls = _polls;
    if (polls == null || _conversationId == 0) return;
    try {
      _pins = await polls.pins(_conversationId);
      notifyListeners();
    } catch (_) {}
  }

  /// Pins [message] for [duration], or unpins it with null. Returns what went wrong, or null.
  Future<String?> pin(WorshipChatMessage message, ChatPinDuration? duration) async {
    final polls = _polls;
    if (polls == null || message.id < 0) return null;
    try {
      _pins = await polls.pin(_conversationId, message.id, duration);
      notifyListeners();
      if (duration != null) unawaited(poll());
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo fijar el mensaje.';
    }
  }

  /// Sends a poll. Returns what went wrong, or null.
  Future<String?> createPoll(String question, List<String> options, bool allowsMultiple) async {
    final polls = _polls;
    if (polls == null) return null;
    try {
      final sent = await polls.create(_conversationId, question, options, allowsMultiple);
      if (!_messages.any((m) => m.id == sent.id)) {
        final pending = _messages.where((m) => m.id < 0).toList();
        _messages = [..._messages.where((m) => m.id > 0), sent, ...pending];
      }
      notifyListeners();
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo enviar la encuesta.';
    }
  }

  /// Votes for [optionId] (or takes the vote back), shown at once and put back
  /// if the API refuses. Returns what went wrong, or null.
  Future<String?> vote(
    WorshipChatMessage message,
    int optionId, {
    required int memberId,
    required String name,
  }) async {
    final polls = _polls;
    final before = message.poll;
    if (polls == null || before == null || message.id < 0 || message.isDeleted) return null;
    final chosen = before.toggle(before.mine(memberId), optionId);
    _setPoll(message.id, before.withVote(chosen, memberId: memberId, name: name));
    notifyListeners();
    try {
      _setPoll(message.id, await polls.vote(_conversationId, message.id, chosen));
      notifyListeners();
      return null;
    } on Failure catch (f) {
      _setPoll(message.id, before);
      notifyListeners();
      return f.message;
    } catch (_) {
      _setPoll(message.id, before);
      notifyListeners();
      return 'No se pudo guardar tu voto.';
    }
  }

  void _setPoll(int id, ChatPoll value) {
    _messages = [for (final m in _messages) m.id == id ? m.withPoll(value) : m];
  }

  void _setReactions(int id, List<ChatReaction> reactions) {
    _messages = [for (final m in _messages) m.id == id ? m.withReactions(reactions) : m];
  }

  static String _key(List<ChatReaction> reactions) =>
      (reactions.map((r) => '${r.who}:${r.emoji}').toList()..sort()).join(',');

  void _replace(int id, WorshipChatMessage message) {
    _messages = [for (final m in _messages) m.id == id ? message : m];
    notifyListeners();
  }

  void _markReadQuietly() => _markRead(_conversationId).catchError((_) {});
}

import 'package:flutter/foundation.dart';

/// The chats picked by pressing and holding, as in WhatsApp: while any is
/// picked, a tap picks or drops a chat instead of opening it.
class ChatSelection extends ValueNotifier<Set<int>> {
  ChatSelection() : super(const {});

  bool get active => value.isNotEmpty;

  bool has(int id) => value.contains(id);

  void toggle(int id) => value = has(id) ? ({...value}..remove(id)) : {...value, id};

  void clear() => value = const {};
}

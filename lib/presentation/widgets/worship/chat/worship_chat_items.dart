import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_message.dart';

/// Newest first (for a reversed list). Each entry is a [WorshipChatMessage] or
/// a [DateTime] (the day separator that sits above its messages).
List<Object> buildWorshipChatItems(List<WorshipChatMessage> oldestFirst) {
  final items = <Object>[];
  DateTime? day;
  for (final m in oldestFirst) {
    if (day == null || !isSameDay(day, m.createdAt)) {
      day = m.createdAt;
      items.add(DateTime(day.year, day.month, day.day));
    }
    items.add(m);
  }
  return items.reversed.toList();
}

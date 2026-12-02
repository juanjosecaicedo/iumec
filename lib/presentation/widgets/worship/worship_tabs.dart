import 'package:material_ui/material_ui.dart';
import 'agenda/worship_agenda_tab.dart';
import 'chat/worship_chats_tab.dart';
import 'organize/worship_organize_tab.dart';
import 'songs/worship_songs_tab.dart';

class WorshipTabSpec {
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
  final WidgetBuilder builder;

  const WorshipTabSpec(this.labelKey, this.icon, this.activeIcon, this.builder);
}

/// The tabs of the ministry. "Organizar" is only for members with an organizer role.
List<WorshipTabSpec> buildWorshipTabs({required bool isOrganizer}) => [
  WorshipTabSpec(
    'Agenda',
    Icons.calendar_month_outlined,
    Icons.calendar_month,
    (_) => const WorshipAgendaTab(),
  ),
  WorshipTabSpec(
    'Canciones',
    Icons.music_note_outlined,
    Icons.music_note,
    (_) => const WorshipSongsTab(),
  ),
  WorshipTabSpec(
    'Chats',
    Icons.chat_bubble_outline,
    Icons.chat_bubble,
    (_) => const WorshipChatsTab(),
  ),
  if (isOrganizer)
    WorshipTabSpec(
      'Organizar',
      Icons.tune_outlined,
      Icons.tune,
      (_) => const WorshipOrganizeTab(),
    ),
];

import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/chat_people_target.dart';
import 'team_info_screen.dart';

/// Opens who is in a team's or a channel's chat.
Future<void> openChatPeople(
  BuildContext context, {
  required int conversationId,
  required ChatPeopleTarget target,
  required String name,
  required ValueChanged<int> onCountChanged,
  ValueChanged<String>? onRenamed,
  String? churchName,
  bool editablePeople = true,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => TeamInfoScreen(
      conversationId: conversationId,
      target: target,
      name: name,
      churchName: churchName,
      editablePeople: editablePeople,
      onRenamed: onRenamed,
      onCountChanged: onCountChanged,
    ),
  ),
);

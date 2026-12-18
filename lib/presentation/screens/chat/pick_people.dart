import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/channel_people.dart';
import '../../../domain/entities/chat_people_target.dart';
import 'add_team_people_screen.dart';

/// Opens the picker; returns the people added (or chosen, for a new channel).
Future<List<ChannelPerson>?> pickPeopleToAdd(
  BuildContext context,
  ChatPeopleTarget target,
  String subtitle,
) => Navigator.of(context).push<List<ChannelPerson>>(
  MaterialPageRoute(
    builder: (_) => AddTeamPeopleScreen(target: target, subtitle: subtitle),
  ),
);

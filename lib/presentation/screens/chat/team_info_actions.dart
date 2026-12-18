import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../providers/team_people_provider.dart';
import '../../widgets/chat/remove_person_sheet.dart';
import '../../widgets/chat/team_notices.dart';
import 'pick_people.dart';

/// Loading, adding and removing people, for the team or channel screen.
mixin TeamInfoActions<T extends StatefulWidget> on State<T> {
  TeamPeopleProvider get peopleProvider;
  ChatPeopleTarget get peopleTarget;
  int get conversationId;
  String get chatName;
  ValueChanged<int> get onCountChanged;

  /// What just happened, shown over the people.
  String? notice;

  bool get isChannel => peopleTarget.kind == ChatPeopleKind.channel;

  Future<void> loadPeople() async {
    if (!mounted) return;
    await peopleProvider.load(conversationId);
    _reportCount();
  }

  void _reportCount() {
    final people = peopleProvider.people;
    if (mounted && people != null) onCountChanged(people.count);
  }

  Future<void> addPeople() async {
    final subtitle = context.tr(isChannel ? 'Al canal {name}' : 'Al equipo {name}');
    final added = await pickPeopleToAdd(
      context,
      peopleTarget,
      subtitle.replaceAll('{name}', chatName),
    );
    if (!mounted || added == null || added.isEmpty) return;
    setState(() => notice = addedPeopleNotice(context, added));
    await loadPeople();
  }

  Future<void> removePerson(ChannelPerson person) async {
    if (!await confirmRemovePerson(context, person.name) || !mounted) return;
    final error = await peopleProvider.remove(peopleTarget, person);
    if (!mounted) return;
    setState(() => notice = removedPersonNotice(context, person.name, error));
    _reportCount();
  }
}

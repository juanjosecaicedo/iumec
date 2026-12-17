import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';

/// What to tell the leader after adding [people].
String addedPeopleNotice(BuildContext context, List<ChannelPerson> people) =>
    people.length == 1
    ? context
          .tr('{name} ya puede ver y escribir en el canal.')
          .replaceAll('{name}', people.first.name)
    : context
          .tr('{count} personas ya pueden ver y escribir en el canal.')
          .replaceAll('{count}', '${people.length}');

/// What to tell the leader after removing [name], or why it failed.
String removedPersonNotice(BuildContext context, String name, String? error) =>
    error != null
    ? context.tr(error)
    : context
          .tr('{name} ya no está en el equipo.')
          .replaceAll('{name}', name);

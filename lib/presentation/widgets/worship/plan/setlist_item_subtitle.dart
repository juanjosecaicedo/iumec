import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_setlist_item.dart';

/// "Canta Sara · 72 bpm · 4/4" for a song, "Momento · 3 min · Mario" otherwise.
/// Whatever is missing is left out.
String setlistItemSubtitle(BuildContext context, WorshipSetlistItem item) {
  final lead = item.leadName;
  if (item.isSong) {
    return [
      if (lead != null) '${context.tr('Canta')} $lead',
      if (item.tempo != null) '${item.tempo} bpm',
      ?item.timeSignature,
    ].join(' · ');
  }
  return [
    context.tr('Momento'),
    if (item.durationMinutes != null) '${item.durationMinutes} min',
    ?lead,
  ].join(' · ');
}

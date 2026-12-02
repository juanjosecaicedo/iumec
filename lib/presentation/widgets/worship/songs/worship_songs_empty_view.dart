import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';

/// No rows: either the filters left nothing or the library has no songs.
class WorshipSongsEmptyView extends StatelessWidget {
  final WorshipSongsProvider provider;

  const WorshipSongsEmptyView({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.hasFilters) {
      return PrayerEmptyOrErrorView(
        icon: Icons.filter_alt_off_outlined,
        title: context.tr('Ninguna canción coincide con los filtros'),
        subtitle: context.tr('Prueba con otros valores o quita los filtros.'),
        actionLabel: 'Quitar filtros',
        onAction: provider.clearFilters,
      );
    }
    return PrayerEmptyOrErrorView(
      icon: Icons.music_note_outlined,
      title: context.tr('No hay canciones'),
      subtitle: context.tr(switch (provider.library) {
        SongLibrary.shared =>
          'Aún no hay canciones compartidas por otras iglesias.',
        SongLibrary.saved =>
          'Toca el corazón de una canción para guardarla aquí.',
        SongLibrary.own => 'Tu biblioteca está vacía.',
      }),
    );
  }
}

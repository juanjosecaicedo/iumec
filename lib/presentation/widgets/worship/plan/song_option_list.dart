import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_option.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import '../common/worship_key_chip.dart';

/// Results of the song search: loading, error, empty or the songs to pick.
class SongOptionList extends StatelessWidget {
  final List<WorshipSongOption>? songs;
  final String? error;
  final VoidCallback onRetry;
  final ValueChanged<WorshipSongOption> onPick;

  const SongOptionList({
    super.key,
    required this.songs,
    required this.error,
    required this.onRetry,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final list = songs;
    if (error != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: context.tr(error!),
        actionLabel: 'Reintentar',
        onAction: onRetry,
      );
    }
    if (list == null) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.music_off_outlined,
        title: context.tr('Sin resultados'),
        subtitle: context.tr('Solo puedes agregar canciones de tu iglesia.'),
      );
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) => ListTile(
        title: Text(list[i].title),
        subtitle: list[i].artist == null ? null : Text(list[i].artist!),
        trailing: list[i].defaultKey == null
            ? null
            : WorshipKeyChip(list[i].defaultKey!),
        onTap: () => onPick(list[i]),
      ),
    );
  }
}

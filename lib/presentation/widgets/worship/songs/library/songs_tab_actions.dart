import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_songs_provider.dart';
import '../../../../screens/worship/metronome_screen.dart';
import '../../../../screens/worship/worship_song_form_screen.dart';
import 'song_add_menu.dart';

/// App bar actions of the songs tab: the metronome, for everyone, and the add
/// menu for those who manage songs.
class SongsTabActions extends StatelessWidget {
  final WorshipSongsProvider provider;
  final bool canManage;
  final void Function(Widget screen) onPush;

  const SongsTabActions({
    super.key,
    required this.provider,
    required this.canManage,
    required this.onPush,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.tr('Metrónomo'),
          icon: const Icon(Icons.av_timer),
          onPressed: () => onPush(const MetronomeScreen()),
        ),
        if (canManage)
          SongAddMenu(
            provider: provider,
            onNewSong: () => onPush(const WorshipSongFormScreen()),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/worship_song.dart';
import '../../../providers/worship_songs_provider.dart';
import 'library/songs_tab_actions.dart';
import 'shared_songs_help.dart';
import 'song_library_title.dart';
import 'worship_song_list.dart';
import 'worship_songs_filters.dart';

/// The library with its app bar: title (own or shared), filters and songs.
class WorshipSongsLibrary extends StatelessWidget {
  final WorshipSongsProvider provider;
  final bool canManage;

  /// The song open beside the list (wide screens), shown as selected.
  final int? selectedId;
  final ValueChanged<WorshipSong> onOpen;
  final ValueChanged<WorshipSong> onCopy;
  final ValueChanged<WorshipSong> onEdit;
  final void Function(Widget screen) onPush;

  const WorshipSongsLibrary({
    super.key,
    required this.provider,
    required this.canManage,
    required this.onOpen,
    required this.onCopy,
    required this.onEdit,
    required this.onPush,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<WorshipSongsProvider>(
            builder: (_, p, _) =>
                SongLibraryTitle(provider: p, canManage: canManage),
          ),
          actions: [
            SongsTabActions(
              provider: provider,
              canManage: canManage,
              onPush: onPush,
            ),
          ],
        ),
        body: Consumer<WorshipSongsProvider>(
          builder: (context, p, _) => Column(
            children: [
              WorshipSongsFilters(provider: p),
              if (p.shared) const SharedSongsHelp(),
              Expanded(
                child: WorshipSongList(
                  provider: p,
                  canManage: canManage,
                  selectedId: selectedId,
                  onOpen: onOpen,
                  onCopy: onCopy,
                  onEdit: onEdit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

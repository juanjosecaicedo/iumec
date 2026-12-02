import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../../domain/entities/worship_song.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_songs_provider.dart';
import '../../../screens/worship/worship_song_chart_screen.dart';
import '../../../screens/worship/worship_song_form_screen.dart';
import 'library/song_add_menu.dart';
import 'shared_songs_help.dart';
import 'song_library_title.dart';
import 'worship_song_list.dart';
import 'worship_songs_filters.dart';

/// "Canciones" tab: own library and the library shared by other churches.
class WorshipSongsTab extends StatefulWidget {
  /// Only for tests; the app gets the provider from the service locator.
  final WorshipSongsProvider? provider;

  const WorshipSongsTab({super.key, this.provider});

  @override
  State<WorshipSongsTab> createState() => _WorshipSongsTabState();
}

class _WorshipSongsTabState extends State<WorshipSongsTab> {
  late final WorshipSongsProvider _provider =
      widget.provider ?? sl<WorshipSongsProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
  }

  void _push(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _copy(WorshipSong song) async {
    final result = await _provider.copy(song.id);
    if (!mounted) return;
    final text = switch (result) {
      SongCopyResult.copied => 'Canción copiada a tu biblioteca',
      SongCopyResult.alreadyThere => 'Ya estaba en tu biblioteca',
      SongCopyResult.failed =>
        _provider.actionError ?? 'No se pudo copiar la canción.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(text))));
  }

  @override
  Widget build(BuildContext context) {
    final canManage = context.watch<WorshipAccessProvider>().can(
      WorshipAbility.manageSongs,
    );
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<WorshipSongsProvider>(
            builder: (_, p, _) =>
                SongLibraryTitle(provider: p, canManage: canManage),
          ),
          actions: [
            if (canManage)
              SongAddMenu(
                provider: _provider,
                onNewSong: () => _push(const WorshipSongFormScreen()),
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
                  onOpen: (s) => _push(
                    WorshipSongChartScreen(songId: s.id, isOwn: !p.shared),
                  ),
                  onCopy: _copy,
                  onEdit: (s) => _push(WorshipSongFormScreen(songId: s.id)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

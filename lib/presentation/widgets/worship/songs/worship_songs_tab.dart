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
import '../common/worship_master_detail.dart';
import 'worship_songs_library.dart';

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
  WorshipSong? _selected;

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
    return LayoutBuilder(
      builder: (context, c) {
        final beside = WorshipMasterDetail.fits(c.maxWidth);
        final selected = beside ? _selected : null;
        final library = WorshipSongsLibrary(
          provider: _provider,
          canManage: canManage,
          selectedId: selected?.id,
          // On wide screens the chart opens beside the list.
          onOpen: (s) => beside
              ? setState(() => _selected = s)
              : _push(_chart(s)),
          onCopy: _copy,
          onEdit: (s) => _push(WorshipSongFormScreen(songId: s.id)),
          onPush: _push,
        );
        if (!beside) return library;
        return WorshipMasterDetail(
          master: library,
          detail: selected == null ? null : _chart(selected),
          detailKey: ValueKey(selected?.id),
          emptyIcon: Icons.queue_music_outlined,
          emptyText: 'Elige una canción para ver su partitura',
        );
      },
    );
  }

  Widget _chart(WorshipSong s) =>
      WorshipSongChartScreen(songId: s.id, isOwn: !_provider.shared);
}

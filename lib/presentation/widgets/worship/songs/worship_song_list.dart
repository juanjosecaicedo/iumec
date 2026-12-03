import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song.dart';
import '../../../providers/worship_songs_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'worship_song_row.dart';
import 'worship_songs_empty_view.dart';

class WorshipSongList extends StatefulWidget {
  final WorshipSongsProvider provider;
  final bool canManage;
  final int? selectedId;
  final ValueChanged<WorshipSong> onOpen;
  final ValueChanged<WorshipSong> onCopy;
  final ValueChanged<WorshipSong> onEdit;

  const WorshipSongList({
    super.key,
    required this.provider,
    required this.canManage,
    this.selectedId,
    required this.onOpen,
    required this.onCopy,
    required this.onEdit,
  });

  @override
  State<WorshipSongList> createState() => _WorshipSongListState();
}

class _WorshipSongListState extends State<WorshipSongList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) widget.provider.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    if (p.loading) return const Center(child: CircularProgressIndicator());
    if (p.error != null && p.items.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: context.tr(p.error!),
        actionLabel: 'Reintentar',
        onAction: p.load,
      );
    }
    if (p.items.isEmpty) return WorshipSongsEmptyView(provider: p);
    return RefreshIndicator(
      onRefresh: p.refresh,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: p.items.length + (p.loadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i >= p.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final s = p.items[i];
          return WorshipSongRow(
            song: s,
            shared: p.shared,
            inLibrary: p.isInLibrary(s.id),
            copying: p.isCopying(s.id),
            selected: s.id == widget.selectedId,
            onTap: () => widget.onOpen(s),
            onCopy: widget.canManage ? () => widget.onCopy(s) : null,
            onEdit: widget.canManage && !p.shared
                ? () => widget.onEdit(s)
                : null,
            onFavorite: p.shared || p.isFavoriting(s.id)
                ? null
                : () => p.toggleFavorite(s),
          );
        },
      ),
    );
  }
}

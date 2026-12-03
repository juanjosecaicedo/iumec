import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_song_files_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/files/song_file_add_button.dart';
import '../../widgets/worship/songs/files/song_files_list.dart';

/// "Archivos" of a song for its editors: audio, documents, images and links,
/// with upload, add link, rename and delete.
class WorshipSongFilesScreen extends StatefulWidget {
  final int songId;
  final String title;
  final WorshipSongFilesProvider? provider;

  const WorshipSongFilesScreen({
    super.key,
    required this.songId,
    required this.title,
    this.provider,
  });

  @override
  State<WorshipSongFilesScreen> createState() => _WorshipSongFilesScreenState();
}

class _WorshipSongFilesScreenState extends State<WorshipSongFilesScreen> {
  late final WorshipSongFilesProvider _provider =
      widget.provider ?? sl<WorshipSongFilesProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load(widget.songId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<WorshipSongFilesProvider>(
        builder: (context, p, _) => WorshipScaffold(
          appBar: AppBar(
            title: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Archivos')),
              subtitle: Text(widget.title, maxLines: 1),
            ),
            actions: [SongFileAddButton(provider: p)],
            bottom: p.busy
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(2),
                    child: LinearProgressIndicator(minHeight: 2),
                  )
                : null,
          ),
          body: p.loading
              ? const Center(child: CircularProgressIndicator())
              : SongFilesList(provider: p),
        ),
      ),
    );
  }
}

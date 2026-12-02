import 'package:material_ui/material_ui.dart';
import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/worship_song_option.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import 'song_option_list.dart';
import 'song_search_field.dart';

Future<void> showAddSongSheet(
  BuildContext context,
  WorshipSetlistEditorProvider editor,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _SongPicker(editor: editor),
);

class _SongPicker extends StatefulWidget {
  final WorshipSetlistEditorProvider editor;
  const _SongPicker({required this.editor});

  @override
  State<_SongPicker> createState() => _SongPickerState();
}

class _SongPickerState extends State<_SongPicker> {
  List<WorshipSongOption>? _songs;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _search('');
    });
  }

  Future<void> _search(String query) async {
    final mine = ++_request;
    setState(() => _error = null);
    String? error;
    List<WorshipSongOption>? songs;
    try {
      songs = await widget.editor.searchSongs(query);
    } on Failure catch (f) {
      error = f.message;
    } catch (_) {
      error = 'No se pudo buscar canciones.';
    }
    if (!mounted || mine != _request) return;
    setState(() {
      _songs = songs ?? _songs;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.8,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        children: [
          SongSearchField(onChanged: _search),
          Expanded(
            child: SongOptionList(
              songs: _songs,
              error: _error,
              onRetry: () => _search(''),
              onPick: (song) {
                widget.editor.addSong(song);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    ),
  );
}

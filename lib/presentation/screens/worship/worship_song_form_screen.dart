import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../providers/worship_songs_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/editor/song_form_app_bar.dart';
import '../../widgets/worship/songs/editor/song_form_check.dart';
import '../../widgets/worship/songs/editor/song_form_tabs.dart';
import '../../widgets/worship/songs/song_form_controller.dart';

/// Create ([songId] null) or edit a song in three tabs: Details, Content
/// (sections with chords) and Structure. Needs the manage-songs ability.
class WorshipSongFormScreen extends StatefulWidget {
  final int? songId;
  final WorshipSongsProvider? provider;
  const WorshipSongFormScreen({super.key, this.songId, this.provider});

  @override
  State<WorshipSongFormScreen> createState() => _WorshipSongFormScreenState();
}

class _WorshipSongFormScreenState extends State<WorshipSongFormScreen> {
  late final WorshipSongsProvider _provider =
      widget.provider ?? sl<WorshipSongsProvider>();
  final _form = SongFormController();
  late bool _loading = widget.songId != null;
  bool _loadFailed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.songId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadSong();
      });
    }
  }

  Future<void> _loadSong() async {
    _loadFailed = false;
    _error = null;
    setState(() => _loading = true);
    try {
      _form.fill(await _provider.loadSong(widget.songId!));
    } catch (e) {
      _error = songFormError(e, 'No se pudo cargar la canción.');
      _loadFailed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save(BuildContext tabsContext) async {
    final problem = songFormProblem(tabsContext, _form);
    setState(() => _error = problem);
    if (problem != null) return;
    setState(() => _saving = true);
    try {
      await _provider.saveSong(_form.draft(), id: widget.songId);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      _error = songFormError(e, 'No se pudo guardar la canción.');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.songId == null ? 'Nueva canción' : 'Editar canción';
    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (tabs) => WorshipScaffold(
          maxWidth: WorshipWidths.form,
          appBar: SongFormAppBar(
            title: title,
            canSave: !_loading && !_loadFailed && !_saving,
            onSave: () => _save(tabs),
          ),
          body: SongFormTabs(
            form: _form,
            provider: _provider,
            state: (loading: _loading, failed: _loadFailed, saving: _saving),
            error: _error,
            onRetry: _loadSong,
            onSave: () => _save(tabs),
            onChanged: () => setState(() {}),
          ),
        ),
      ),
    );
  }
}

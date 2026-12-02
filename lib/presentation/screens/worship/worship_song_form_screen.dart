import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_songs_provider.dart';
import '../../widgets/worship/songs/song_form_actions.dart';
import '../../widgets/worship/songs/song_form_controller.dart';
import '../../widgets/worship/songs/song_form_fields.dart';

/// Create ([songId] null) or edit a song. Needs the manage-songs ability.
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
  final _formKey = GlobalKey<FormState>();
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
    setState(() {
      _loading = true;
      _loadFailed = false;
      _error = null;
    });
    try {
      _form.fill(await _provider.loadSong(widget.songId!));
    } catch (e) {
      _error = songFormError(e, 'No se pudo cargar la canción.');
      _loadFailed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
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
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(title))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? SongFormLoadError(error: _error, onRetry: _loadSong)
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SongFormFields(form: _form, onChanged: () => setState(() {})),
                  SongFormActions(
                    error: _error,
                    saving: _saving,
                    onSave: _save,
                  ),
                ],
              ),
            ),
    );
  }
}

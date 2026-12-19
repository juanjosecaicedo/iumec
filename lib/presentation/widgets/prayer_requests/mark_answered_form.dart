import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_request.dart';
import 'mark_answered_sheet.dart';
import 'testimony_share_card.dart';

class MarkAnsweredForm extends StatefulWidget {
  final PrayerRequest request;
  const MarkAnsweredForm({super.key, required this.request});

  @override
  State<MarkAnsweredForm> createState() => _MarkAnsweredFormState();
}

class _MarkAnsweredFormState extends State<MarkAnsweredForm> {
  final _noteCtrl = TextEditingController();
  bool _share = false;
  bool _anonymous = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _anonymous = widget.request.isAnonymous;
    _noteCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final note = _noteCtrl.text.trim();
    if (_share && note.isEmpty) {
      setState(() => _error = context.tr('Cuéntanos cómo respondió Dios para compartirlo.'));
      return;
    }
    Navigator.of(context).pop(MarkAnsweredResult(note: note, shareAsTestimony: _share, anonymous: _anonymous));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('¡Oración respondida!'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.request.title, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              maxLines: 4,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: context.tr('¿Cómo respondió Dios?'),
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            TestimonyShareCard(
              share: _share,
              anonymous: _anonymous,
              preview: _noteCtrl.text.trim(),
              onShareChanged: (v) => setState(() {
                _share = v;
                _error = null;
              }),
              onAnonymousChanged: (v) => setState(() => _anonymous = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _save,
              child: Text(context.tr('Guardar')),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_upload.dart';
import 'worship_chat_attach_button.dart';
import 'worship_chat_pending_files.dart';
import 'worship_chat_text_field.dart';

class WorshipChatComposer extends StatefulWidget {
  final void Function(String text, List<WorshipUpload> files) onSend;
  const WorshipChatComposer({super.key, required this.onSend});

  @override
  State<WorshipChatComposer> createState() => _WorshipChatComposerState();
}

class _WorshipChatComposerState extends State<WorshipChatComposer> {
  final _controller = TextEditingController();
  List<WorshipUpload> _files = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(List<WorshipUpload> picked) => setState(
    () => _files = [..._files, ...picked].take(chatMaxFiles).toList(),
  );

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty && _files.isEmpty) return;
    final files = _files;
    _controller.clear();
    setState(() => _files = []);
    widget.onSend(text, files);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_files.isNotEmpty)
              WorshipChatPendingFiles(
                files: _files,
                onRemove: (i) => setState(() => _files = [..._files]..removeAt(i)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
              child: Row(
                children: [
                  WorshipChatAttachButton(
                    onPicked: _add,
                    enabled: _files.length < chatMaxFiles,
                  ),
                  Expanded(
                    child: WorshipChatTextField(
                      controller: _controller,
                      onSubmit: _submit,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: context.tr('Enviar'),
                    onPressed: _submit,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      backgroundColor: cs.primaryContainer,
                      foregroundColor: cs.onPrimaryContainer,
                    ),
                    icon: const Icon(Icons.send_outlined),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

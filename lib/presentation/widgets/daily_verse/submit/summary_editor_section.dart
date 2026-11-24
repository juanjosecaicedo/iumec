import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/summary_format.dart';
import '../../../../core/utils/summary_markup.dart';
import '../summary/summary_html_view.dart';
import 'summary_toolbar.dart';

/// Optional reflection shown as a third story. Uses light markup that is
/// converted to HTML on submit (see `summary_markup.dart`).
class SummaryEditorSection extends StatefulWidget {
  final TextEditingController controller;
  final int maxLength;

  const SummaryEditorSection({super.key, required this.controller, required this.maxLength});

  @override
  State<SummaryEditorSection> createState() => _SummaryEditorSectionState();
}

class _SummaryEditorSectionState extends State<SummaryEditorSection> {
  bool _preview = false;

  void _format(SummaryFormat format) {
    widget.controller.value = applySummaryFormat(widget.controller.value, format);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(context.tr('Resumen'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(10)),
              child: Text(context.tr('Opcional'), style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('Si escribes un resumen, aparecerá como una tercera historia después del video.'),
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            children: [
              SummaryToolbar(
                onFormat: _format,
                previewing: _preview,
                onTogglePreview: () => setState(() => _preview = !_preview),
              ),
              if (_preview)
                Container(
                  constraints: const BoxConstraints(minHeight: 160),
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  child: SummaryHtmlView(
                    html: summaryMarkupToHtml(widget.controller.text) ?? '',
                    color: cs.onSurface,
                    fontSize: 15,
                  ),
                )
              else
                TextField(
                  controller: widget.controller,
                  minLines: 6,
                  maxLines: 14,
                  maxLength: widget.maxLength,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.all(14),
                    hintText: context.tr('¿Qué te habló este versículo?'),
                    helperText: context.tr('**negrita**  _cursiva_  - lista  > cita'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

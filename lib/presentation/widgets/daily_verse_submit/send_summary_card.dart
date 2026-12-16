import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'full_preview_dialog.dart';
import 'submit_texts.dart';

const _fontNames = {'sans': 'Sans', 'serif': 'Serif', 'display': 'Display', 'mono': 'Mono'};
const _alignNames = {'left': 'Izquierda', 'center': 'Centro', 'right': 'Derecha'};

/// What is about to be sent, and a full preview of it.
class SendSummaryCard extends StatelessWidget {
  const SendSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    final d = p.draft;
    final video = p.picked?.name ?? (d.hasExistingVideo ? context.tr('Video actual') : context.tr('Sin video'));
    final rows = [
      (context.tr('Cita'), submitReference(p)),
      (context.tr('Video'), video),
      (context.tr('Diseño'), '${_fontNames[d.font] ?? d.font} · ${context.tr(_alignNames[d.alignment] ?? d.alignment)}'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.tr('RESUMEN'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 72, child: Text(label, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
              Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
            ]),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
            onPressed: () => showFullPreviewDialog(context, p),
            child: Text(context.tr('Ver vista previa completa')),
          ),
        ),
      ]),
    );
  }
}

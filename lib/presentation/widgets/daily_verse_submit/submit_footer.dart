import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_draft_validator.dart';
import '../../providers/daily_verse_submit_provider.dart';

/// Back and next, or send on the last step. Waits while the video uploads.
class SubmitFooter extends StatelessWidget {
  const SubmitFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    final last = p.step == DailyVerseFormSteps.send;
    final busy = p.sending || p.uploading;
    final label = p.uploading
        ? context.tr('Subiendo video…')
        : last
            ? context.tr('Enviar versículo')
            : context.tr(p.step == DailyVerseFormSteps.verse ? 'Siguiente: diseño' : 'Siguiente: enviar');
    // The form's main action is the solid green button of the design.
    final main = FilledButton(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: cs.primary, foregroundColor: cs.onPrimary),
      onPressed: busy ? null : () => last ? p.send() : p.goTo(p.step + 1),
      child: p.sending
          ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: cs.onPrimary))
          : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
    return Row(children: [
      if (p.step > DailyVerseFormSteps.verse) ...[
        SizedBox(
          width: 110,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: p.sending ? null : () => p.goTo(p.step - 1),
            child: Text(context.tr('Atrás')),
          ),
        ),
        const SizedBox(width: 10),
      ],
      Expanded(child: main),
    ]);
  }
}

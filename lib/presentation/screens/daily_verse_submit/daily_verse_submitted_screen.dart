import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../../domain/entities/daily_verse_my_assignment.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_verse_submit/sent_check_mark.dart';
import '../../widgets/my_daily_verses/assignment/assignment_submitted.dart';
import '../../../domain/entities/daily_verse_draft.dart';
import '../../widgets/daily_verse_submit/verse_card_preview.dart';
import 'submitted_edit_button.dart';

/// Thanks the member once the verse is sent, says when it goes live and,
/// if the settings allow it, lets them edit it again.
class DailyVerseSubmittedScreen extends StatelessWidget {
  final DailyVerseMyAssignment assignment;
  final DailyVerseConfig config;
  final DailyVerse verse;

  const DailyVerseSubmittedScreen({super.key, required this.assignment, required this.config, required this.verse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ChallengeReadable(
          maxWidth: 560,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [
                    const SizedBox(height: 32),
                    const SentCheckMark(),
                    const SizedBox(height: 18),
                    Text(context.tr('¡Gracias por sembrar la Palabra!'), textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 26, height: 1.25, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Text(
                      '${context.tr(config.requireApproval ? 'Tu versículo quedó en revisión.' : 'Tu versículo quedó listo.')} '
                      '${publishLine(context, assignment.assignedDate, config)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    VerseCardPreview(
                      draft: DailyVerseDraft.fromVerse(verse),
                      reference: '${verse.formattedReference} (${verse.bibleVersion})',
                      byline: [verse.memberName, verse.memberChurchName].whereType<String>().join(' · '),
                    ),
                  ]),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: cs.primary, foregroundColor: cs.onPrimary),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.tr('Volver a mis publicaciones')),
              ),
              if (config.allowEditAfterSubmit) ...[const SizedBox(height: 10), const SubmittedEditButton()],
            ]),
          ),
        ),
      ),
    );
  }
}

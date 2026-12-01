import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/assessment_attempt_provider.dart';
import '../../widgets/course_assessment/assessment_labels.dart';
import '../../widgets/course_assessment/assessment_score_header.dart';
import '../../widgets/daily_challenge/motion/challenge_fade_in.dart';
import '../../widgets/prayer_requests/prayer_empty_error_view.dart';
import 'assessment_review_screen.dart';
import 'assessment_routes.dart';

/// Grade of an attempt, with the review and a new attempt when allowed.
class AssessmentResultScreen extends StatelessWidget {
  const AssessmentResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AssessmentAttemptProvider>();
    final r = p.result;
    final cs = Theme.of(context).colorScheme;
    if (p.loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: PrayerEmptyOrErrorView(icon: Icons.error_outline, title: context.tr('No se pudo cargar'), subtitle: p.error ?? ''),
      );
    }

    final message = r.passed
        ? context.tr('Tu nota quedó registrada en el curso.')
        : r.canRetry
            ? '${context.tr('Repasa la lección y vuelve a intentarlo.')} ${AssessmentLabels.attemptsLeft(context, r.attemptsLeft)}.'
            : context.tr('Usaste todos tus intentos. Habla con tu tutor si necesitas otro.');

    return Scaffold(
      appBar: AppBar(title: Text(r.title), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: staggered([
          AssessmentScoreHeader(result: r),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.4, color: cs.onSurfaceVariant)),
          if (!r.answersRevealed) ...[
            const SizedBox(height: 12),
            Text(
              context.tr('Las respuestas correctas no se muestran en esta evaluación.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ]),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (r.answersRevealed && r.review.isNotEmpty)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => AssessmentReviewScreen(title: r.title, items: r.review)),
                ),
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(context.tr('Ver mis respuestas')),
              ),
            const SizedBox(height: 10),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: () {
                if (!r.canRetry) return Navigator.of(context).pop();
                Navigator.of(context).pushReplacement(assessmentAttemptRoute(r.assessmentId));
              },
              child: Text(r.canRetry ? context.tr('Intentar de nuevo') : context.tr('Volver al curso')),
            ),
            if (r.canRetry)
              TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('Volver al curso'))),
          ],
        ),
      ),
    );
  }
}

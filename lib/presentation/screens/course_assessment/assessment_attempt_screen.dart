import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/assessment_attempt_provider.dart';
import '../../widgets/course_assessment/assessment_exit_dialog.dart';
import '../../widgets/course_assessment/assessment_nav_bar.dart';
import '../../widgets/course_assessment/assessment_progress_header.dart';
import '../../widgets/course_assessment/assessment_question_view.dart';
import '../../widgets/course_assessment/assessment_submit_sheet.dart';
import '../../widgets/course_assessment/assessment_unavailable_view.dart';
import 'assessment_routes.dart';

/// One question at a time. When the time runs out the answers are sent.
class AssessmentAttemptScreen extends StatefulWidget {
  const AssessmentAttemptScreen({super.key});

  @override
  State<AssessmentAttemptScreen> createState() => _AssessmentAttemptScreenState();
}

class _AssessmentAttemptScreenState extends State<AssessmentAttemptScreen> {
  bool _autoSent = false;

  Future<void> _send() async {
    final p = context.read<AssessmentAttemptProvider>();
    final result = await p.submit();
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.submitError ?? context.tr('No se pudo enviar.'))));
      return;
    }
    result.passed ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    showAssessmentResult(context);
  }

  Future<void> _finish(AssessmentAttemptProvider p) async {
    final choice = await showAssessmentSubmitSheet(context,
        answered: p.answeredCount, total: p.questions.length, unanswered: p.unansweredNumbers);
    if (!mounted) return;
    if (choice == true) await _send();
    if (choice is int) p.goTo(choice - 1);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AssessmentAttemptProvider>();
    final q = p.current;
    if (p.timeIsUp && !_autoSent && p.result == null) {
      _autoSent = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _send());
    }
    if (p.loading || (q == null && p.error == null)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (q == null) return AssessmentUnavailableView(message: p.error ?? '');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmAssessmentExit(context) && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(p.attempt?.title ?? ''),
          bottom: AssessmentProgressHeader(
            number: p.index + 1,
            total: p.questions.length,
            answered: p.answeredCount,
            remainingSeconds: p.remainingSeconds,
          ),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: AssessmentQuestionView(
            key: ValueKey(q.id),
            question: q,
            selectedOptionId: p.selectedFor(q.id),
            onSelect: p.submitting || p.timeIsUp ? null : p.choose,
          ),
        ),
        bottomNavigationBar: AssessmentNavBar(
          canGoBack: p.index > 0,
          isLast: p.isLast,
          busy: p.submitting,
          onBack: () => p.goTo(p.index - 1),
          onNext: () => p.goTo(p.index + 1),
          onFinish: () => _finish(p),
        ),
      ),
    );
  }
}

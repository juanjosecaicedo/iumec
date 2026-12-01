import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/assessment_attempt_provider.dart';
import 'assessment_attempt_screen.dart';
import 'assessment_result_screen.dart';

/// Opens an evaluation; [onFinished] runs when the member comes back
/// (to refresh the course progress and grades).
Future<void> openAssessment(BuildContext context, int assessmentId, {VoidCallback? onFinished}) async {
  await Navigator.of(context).push(assessmentAttemptRoute(assessmentId));
  onFinished?.call();
}

Future<void> openAssessmentResult(BuildContext context, int attemptId, {VoidCallback? onFinished}) async {
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ChangeNotifierProvider<AssessmentAttemptProvider>(
      create: (_) => sl<AssessmentAttemptProvider>()..loadResult(attemptId),
      child: const AssessmentResultScreen(),
    ),
  ));
  onFinished?.call();
}

MaterialPageRoute<void> assessmentAttemptRoute(int assessmentId) => MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider<AssessmentAttemptProvider>(
        create: (_) => sl<AssessmentAttemptProvider>()..start(assessmentId),
        child: const AssessmentAttemptScreen(),
      ),
    );

/// Shows the result with the same provider that sent the attempt.
void showAssessmentResult(BuildContext context) {
  final provider = context.read<AssessmentAttemptProvider>();
  Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
    builder: (_) => ChangeNotifierProvider<AssessmentAttemptProvider>.value(
      value: provider,
      child: const AssessmentResultScreen(),
    ),
  ));
}

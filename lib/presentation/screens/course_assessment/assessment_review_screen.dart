import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course_assessment.dart';
import '../../widgets/course_assessment/assessment_review_tile.dart';

/// Every question with the member's choice, the right option and why.
class AssessmentReviewScreen extends StatelessWidget {
  final String title;
  final List<AssessmentReviewItem> items;

  const AssessmentReviewScreen({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final wrong = items.where((i) => !i.isCorrect).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Mis respuestas')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(22),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(wrong == 0
                ? context.tr('¡Todas correctas!')
                : context.tr('{n} para repasar').replaceAll('{n}', '$wrong')),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final item in items) AssessmentReviewTile(item: item),
        ],
      ),
    );
  }
}

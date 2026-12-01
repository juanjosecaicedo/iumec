import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../prayer_requests/prayer_empty_error_view.dart';

/// Shown when an attempt cannot open (lesson pending, no attempts left…).
class AssessmentUnavailableView extends StatelessWidget {
  final String message;

  const AssessmentUnavailableView({super.key, required this.message});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: PrayerEmptyOrErrorView(
          icon: Icons.lock_outline_rounded,
          title: context.tr('No puedes presentar la evaluación'),
          subtitle: message,
        ),
      );
}

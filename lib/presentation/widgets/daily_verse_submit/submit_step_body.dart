import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/daily_verse_draft_validator.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'design_step.dart';
import 'send_step.dart';
import 'verse_content_card.dart';
import 'video_section_card.dart';

/// The fields of the current step.
class SubmitStepBody extends StatelessWidget {
  /// Wide screens show the preview in its own pane.
  final bool sidePreview;

  const SubmitStepBody({super.key, this.sidePreview = false});

  @override
  Widget build(BuildContext context) {
    final step = context.select<DailyVerseSubmitProvider, int>((p) => p.step);
    final Widget body = switch (step) {
      DailyVerseFormSteps.verse => const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          VerseContentCard(),
          SizedBox(height: 16),
          VideoSectionCard(),
        ]),
      DailyVerseFormSteps.design => DesignStep(showPreview: !sidePreview),
      _ => const SendStep(),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(key: ValueKey(step), child: body),
    );
  }
}

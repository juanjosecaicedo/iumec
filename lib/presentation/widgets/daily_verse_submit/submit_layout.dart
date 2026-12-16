import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'submit_footer.dart';
import 'submit_live_preview.dart';
import 'submit_step_body.dart';
import 'submit_steps_indicator.dart';

/// Phones and tablets in portrait: steps, fields and the buttons pinned at
/// the bottom. From 840 px: the form on the left and a live preview that
/// stays on the right, as in the web.
class SubmitLayout extends StatelessWidget {
  const SubmitLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = ChallengeBreakpoints.isWide(c.maxWidth);
      final form = Column(children: [
        const Padding(padding: EdgeInsets.fromLTRB(16, 10, 16, 0), child: SubmitStepsIndicator()),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [SubmitStepBody(sidePreview: wide)],
          ),
        ),
        const SafeArea(top: false, minimum: EdgeInsets.fromLTRB(16, 8, 16, 16), child: SubmitFooter()),
      ]);
      if (!wide) return ChallengeReadable(child: form);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: form),
            SizedBox(
              width: 380,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 20, 24, 24),
                children: [
                  Text(context.tr('Vista previa en vivo'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  const SubmitLivePreview(),
                ],
              ),
            ),
          ]),
        ),
      );
    });
  }
}

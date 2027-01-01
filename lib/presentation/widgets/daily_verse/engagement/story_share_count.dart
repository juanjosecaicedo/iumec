import 'package:material_ui/material_ui.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import '../../rolling_counter/rolling_counter.dart';

/// Times the verse was shared, beside the share button of the story.
class StoryShareCount extends StatelessWidget {
  final DailyVerseEngagementProvider engagement;

  const StoryShareCount({super.key, required this.engagement});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: engagement,
    builder: (context, _) => RollingCounter(
        value: engagement.summary.sharesCount,
        hideZero: true,
        gap: 5,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
  );
}

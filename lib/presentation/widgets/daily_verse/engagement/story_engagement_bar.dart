import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'reaction_picker.dart';
import 'story_engagement_buttons.dart';

/// Bottom bar of the daily verse story: comment entry, comment count and
/// reactions. Lives over the story, so it uses white content on a black scrim.
class StoryEngagementBar extends StatefulWidget {
  final VoidCallback onOpenComments;
  final ValueChanged<bool> onPickerToggled;

  const StoryEngagementBar({
    super.key,
    required this.onOpenComments,
    required this.onPickerToggled,
  });

  @override
  State<StoryEngagementBar> createState() => _StoryEngagementBarState();
}

class _StoryEngagementBarState extends State<StoryEngagementBar> {
  bool _pickerOpen = false;

  void _setPicker(bool open) {
    if (_pickerOpen == open) return;
    setState(() => _pickerOpen = open);
    widget.onPickerToggled(open);
  }

  Future<void> _react(String type) async {
    _setPicker(false);
    final error = await context.read<DailyVerseEngagementProvider>().react(type);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _onHeartTap(DailyVerseEngagementProvider engagement) {
    if (!engagement.canReact) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.tr('Identifícate como miembro para reaccionar.')),
      ));
      return;
    }
    _setPicker(!_pickerOpen);
  }

  @override
  Widget build(BuildContext context) {
    final engagement = context.watch<DailyVerseEngagementProvider>();
    final config = engagement.config;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setPicker(false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_pickerOpen)
            Padding(
              padding: const EdgeInsets.only(right: 12, bottom: 10),
              child: ReactionPicker(
                selected: engagement.summary.myReaction,
                onSelected: _react,
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withValues(alpha: 0.55), Colors.transparent],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
            child: SafeArea(
              top: false,
              child: StoryEngagementButtons(
                summary: engagement.summary,
                showComments: config.commentsEnabled,
                showReactions: config.reactionsEnabled,
                onOpenComments: widget.onOpenComments,
                onHeartTap: () => _onHeartTap(engagement),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

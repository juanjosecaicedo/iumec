import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'reaction_burst.dart';
import 'reaction_tray.dart';
import 'reaction_tray_motion.dart';

/// Reaction tray of the story plus the burst that floats up after picking.
class StoryReactions extends StatefulWidget {
  final DailyVerseEngagementProvider engagement;
  final ValueChanged<bool> onActiveChanged;

  const StoryReactions({
    super.key,
    required this.engagement,
    required this.onActiveChanged,
  });

  @override
  State<StoryReactions> createState() => _StoryReactionsState();
}

class _StoryReactionsState extends State<StoryReactions> {
  String? _burstType;
  int _burstKey = 0;
  Timer? _burstTimer;

  Future<void> _react(String type) async {
    final engagement = widget.engagement;
    final messenger = ScaffoldMessenger.of(context);
    if (!engagement.canReact) {
      messenger.showSnackBar(SnackBar(
        content: Text(context.tr('Identifícate como miembro para reaccionar.')),
      ));
      return;
    }
    final adding = engagement.summary.myReaction != type;
    if (adding && !MediaQuery.disableAnimationsOf(context)) _burst(type);
    final error = await engagement.react(type);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  void _burst(String type) {
    _burstTimer?.cancel();
    setState(() {
      _burstType = type;
      _burstKey++;
    });
    _burstTimer = Timer(ReactionTrayMotion.burst, () {
      if (mounted) setState(() => _burstType = null);
    });
  }

  @override
  void dispose() {
    _burstTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final burst = _burstType;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        ReactionTray(
          selected: widget.engagement.summary.myReaction,
          onSelected: _react,
          onActiveChanged: widget.onActiveChanged,
        ),
        if (burst != null)
          Positioned(
            bottom: 30,
            child: ReactionBurst(key: ValueKey(_burstKey), type: burst),
          ),
      ],
    );
  }
}

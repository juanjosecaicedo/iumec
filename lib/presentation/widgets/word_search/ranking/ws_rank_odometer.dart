import 'package:material_ui/material_ui.dart';
import 'ws_rank_timeline.dart';

/// The member's place, big: the old number slides up and away while the new
/// one comes in from below.
class WsRankOdometer extends StatelessWidget {
  final int? from;
  final int to;
  final int motionId;
  final double size;

  const WsRankOdometer({super.key, required this.from, required this.to, required this.motionId, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: size, height: 1.1, fontWeight: FontWeight.w800);
    final old = from;
    return WsRankTimeline(
      motionId: motionId,
      play: old != null && old != to,
      builder: (context, t) {
        final p = WsRankTimeline.slide(t);
        final h = size * 1.1;
        return ClipRect(
          child: SizedBox(
            height: h,
            child: Stack(clipBehavior: Clip.none, children: [
              if (old != null && p < 1)
                Transform.translate(
                  offset: Offset(0, -h * p),
                  child: Opacity(opacity: 1 - p, child: Text('#$old', style: style.copyWith(color: cs.onSurfaceVariant))),
                ),
              Transform.translate(
                offset: Offset(0, h * (1 - p)),
                child: Opacity(opacity: p, child: Text('#$to', style: style.copyWith(color: cs.primary))),
              ),
            ]),
          ),
        );
      },
    );
  }
}

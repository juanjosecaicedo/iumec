import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_rank_motion.dart';
import '../../word_search/ranking/ws_rank_timeline.dart';

/// What changed, once the rows have moved: green when the member went up
/// (with a short vibration), grey and calm when someone passed them.
class ChallengeRankBanner extends StatelessWidget {
  final ChallengeRankMotion? motion;
  final int motionId;

  const ChallengeRankBanner({super.key, required this.motion, required this.motionId});

  @override
  Widget build(BuildContext context) {
    final m = motion;
    if (m == null || m.places == 0) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return WsRankTimeline(
      motionId: motionId,
      play: true,
      onDone: m.rose ? HapticFeedback.lightImpact : null,
      builder: (context, t) {
        final p = WsRankTimeline.reveal(t);
        return Opacity(
          opacity: p,
          child: Transform.translate(
            offset: Offset(0, -6 * (1 - p)),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: m.rose ? cs.primaryContainer : cs.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Semantics(
                liveRegion: true,
                child: Row(children: [
                  Icon(m.rose ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 18, color: m.rose ? cs.primary : cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _message(context, m),
                      style: TextStyle(fontSize: 14, fontWeight: m.rose ? FontWeight.w600 : FontWeight.w500, color: m.rose ? cs.primary : cs.onSurface),
                    ),
                  ),
                  if (m.fell)
                    Text(context.tr('antes #{n}').replaceAll('{n}', '${m.fromRank}'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _message(BuildContext context, ChallengeRankMotion m) {
    String places(String one, String many) =>
        (m.places == 1 ? context.tr(one) : context.tr(many)).replaceAll('{n}', '${m.places}');
    final other = m.otherName;
    if (m.rose) {
      final moved = places('Subiste 1 puesto', 'Subiste {n} puestos');
      return other == null ? moved : '$moved · ${context.tr('pasaste a {name}').replaceAll('{name}', other)}';
    }
    if (other != null && m.places == 1 && m.pointsBehind <= 0) {
      return context.tr('{name} te pasó').replaceAll('{name}', other);
    }
    if (other != null && m.places == 1) {
      return context.tr('{name} te pasó por {n} pts').replaceAll('{name}', other).replaceAll('{n}', '${m.pointsBehind}');
    }
    return places('Bajaste 1 puesto', 'Bajaste {n} puestos');
  }
}

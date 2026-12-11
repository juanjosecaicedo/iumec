import 'package:material_ui/material_ui.dart';
import 'challenge_breakpoints.dart';

/// A question, a passage or a result: on phones one list with the action
/// pinned at the bottom; on tablets and computers two panes, the [primary]
/// part on the left (on a tinted [panel] if asked) and the [secondary] part
/// with the action on the right.
class ChallengeSplitLayout extends StatelessWidget {
  final List<Widget> primary;
  final List<Widget> secondary;
  final Widget? action;
  final bool panel;

  const ChallengeSplitLayout({super.key, required this.primary, required this.secondary, this.action, this.panel = false});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (!ChallengeBreakpoints.isWide(constraints.maxWidth)) {
        return Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [...primary, ...secondary])),
          if (action != null) SafeArea(top: false, minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: action!),
        ]);
      }

      final cs = Theme.of(context).colorScheme;
      final left = ListView(padding: EdgeInsets.all(panel ? 32 : 0), children: primary);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 5,
                child: panel
                    ? DecoratedBox(
                        decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(24)),
                        child: left,
                      )
                    : left,
              ),
              const SizedBox(width: 28),
              Expanded(
                flex: 4,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: ListView(children: secondary)),
                  if (action != null) Padding(padding: const EdgeInsets.only(top: 12), child: SafeArea(top: false, child: action!)),
                ]),
              ),
            ]),
          ),
        ),
      );
    });
  }
}

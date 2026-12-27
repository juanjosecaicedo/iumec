import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../adaptive/challenge_breakpoints.dart';
import 'challenge_dawn.dart';

/// A question in play. Phones and tablets in portrait: the sunrise with the
/// [question] on top and the [options] below, with the [action] pinned at the
/// bottom. Tablets in landscape and computers: side by side.
class ChallengePlayLayout extends StatelessWidget {
  final Widget bar;
  final Widget question;
  final List<Widget> options;
  final Widget action;
  final bool risen;

  /// How high the sun is, when it climbs little by little.
  final double? climb;

  /// The least of the height the question takes on phones.
  final double top;

  const ChallengePlayLayout({
    super.key,
    required this.bar,
    required this.question,
    required this.options,
    required this.action,
    this.risen = false,
    this.climb,
    this.top = 0.3,
  });

  static const double _panel = 520;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      if (ChallengeBreakpoints.isWide(box.maxWidth)) {
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ChallengeDawn(
              risen: risen,
              climb: climb,
              low: 0.52,
              high: 0.2,
              maxSun: 520,
              child: SafeArea(
                right: false,
                child: ListView(padding: const EdgeInsets.fromLTRB(28, 16, 28, 28), children: [bar, const SizedBox(height: 72), question]),
              ),
            ),
          ),
          Expanded(child: SafeArea(left: false, child: Center(child: SizedBox(width: _panel, child: _options(24, top: 72))))),
        ]);
      }

      return Column(children: [
        ConstrainedBox(
          // Long questions scroll and always leave room for the options.
          constraints: BoxConstraints(minHeight: box.maxHeight * top, maxHeight: box.maxHeight * 0.5),
          child: ChallengeDawn(
            risen: risen,
            climb: climb,
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 72),
                child: ChallengeReadable(maxWidth: 640, child: Column(mainAxisSize: MainAxisSize.min, children: [bar, const SizedBox(height: 12), question])),
              ),
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: LuminaFaithDesignSystem.dawn(context).sky,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SafeArea(top: false, child: ChallengeReadable(maxWidth: 640, child: _options(16))),
            ),
          ),
        ),
      ]);
    });
  }

  Widget _options(double side, {double top = 20}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: ListView(padding: EdgeInsets.fromLTRB(side, top, side, 16), children: options)),
        Padding(padding: EdgeInsets.fromLTRB(side, 8, side, 16), child: action),
      ]);
}

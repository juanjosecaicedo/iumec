import 'package:material_ui/material_ui.dart';

/// A 6×3 word search whose letters light up green one by one, spelling
/// "FE" and then "AMOR".
class OnboardingWordGrid extends StatelessWidget {
  const OnboardingWordGrid({super.key});

  static const _letters = 'AMORLFEZGRACIAPAZJ';

  /// Index of each marked cell → order in which it lights up.
  static const _marks = {5: 0, 6: 1, 0: 2, 1: 3, 2: 4, 3: 5};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final still = MediaQuery.of(context).disableAnimations;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 2400),
      builder: (context, t, _) => GridView.count(
        crossAxisCount: 6,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 1.6,
        children: [
          for (var i = 0; i < _letters.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _lit(i, t) ? cs.primary : cs.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _letters[i],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _lit(i, t) ? cs.onPrimary : cs.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static bool _lit(int i, double t) {
    final order = _marks[i];
    return order != null && t >= 0.3 + order * 0.11;
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../rolling_counter/count_pulse.dart';
import '../rolling_counter/rolling_counter.dart';

/// Like, comment, share or save: an icon, with its total beside it if any.
class NewsActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final int count;
  final bool active;

  /// Its total changes on screen: the number rolls and the icon beats.
  final bool rolling;
  final VoidCallback onPressed;

  const NewsActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.count = 0,
    this.active = false,
    this.rolling = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final image = Icon(icon, size: 26, color: active ? cs.primary : cs.onSurface);
    return Semantics(
      toggled: active,
      child: Tooltip(
        message: tooltip,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: active ? cs.primary : cs.onSurface,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (rolling) ...[
                CountPulse(value: count, child: image),
                RollingCounter(value: count, hideZero: true, gap: 6),
              ] else ...[
                image,
                if (count > 0) ...[const SizedBox(width: 6), Text('$count')],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

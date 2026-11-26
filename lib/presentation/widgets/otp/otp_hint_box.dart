import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Help text with a bold lead, shown above the verify button.
class OtpHintBox extends StatelessWidget {
  final String lead;
  final String text;

  const OtpHintBox({super.key, required this.lead, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$lead ',
              style: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: text),
          ],
        ),
        style: theme.textTheme.bodySmall!.copyWith(fontSize: 13, height: 1.45),
      ),
    );
  }
}

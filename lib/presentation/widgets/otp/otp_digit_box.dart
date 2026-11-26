import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// One cell of [OtpCodeInput].
class OtpDigitBox extends StatelessWidget {
  final String digit;
  final bool isActive;
  final bool hasError;

  const OtpDigitBox({
    super.key,
    required this.digit,
    required this.isActive,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isHighlighted = isActive || !hasError && digit.isNotEmpty;

    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isHighlighted || hasError ? cs.surface : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(
          color: hasError
              ? cs.error
              : (isActive ? cs.primary : cs.outlineVariant),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: isActive && digit.isEmpty
          ? Container(width: 2, height: 28, color: cs.primary)
          : Text(
              digit,
              style: theme.textTheme.headlineMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: hasError ? cs.error : cs.onSurface,
              ),
            ),
    );
  }
}

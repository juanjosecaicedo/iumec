import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Recovery codes are case sensitive, so neither the keyboard nor the app may
/// alter what is typed.
class TwoFactorRecoveryField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final bool hasError;
  final VoidCallback onSubmitted;

  const TwoFactorRecoveryField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.hasError,
    required this.onSubmitted,
  });

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final idle = _border(hasError ? cs.error : cs.outlineVariant);

    return TextField(
      key: const ValueKey('recovery_code_field'),
      controller: controller,
      enabled: enabled,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmitted(),
      cursorColor: cs.primary,
      // Sized so a whole code (21 characters) is visible on a phone.
      style: theme.textTheme.headlineSmall!.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: hasError ? cs.error : cs.onSurface,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: cs.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 19),
        prefixIcon: const Icon(Icons.vpn_key_outlined, size: 18),
        enabledBorder: idle,
        disabledBorder: idle,
        focusedBorder: _border(hasError ? cs.error : cs.primary, 1.5),
      ),
    );
  }
}

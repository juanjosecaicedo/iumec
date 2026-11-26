import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Gray until the code is complete; keeps its active look while verifying.
class OtpSubmitButton extends StatelessWidget {
  /// Defaults to "Verificar".
  final String? label;
  final bool isVerifying;
  final VoidCallback? onPressed;

  const OtpSubmitButton({
    super.key,
    this.label,
    required this.isVerifying,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const ValueKey('otp_submit'),
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.fromHeight(54)),
      ),
      // A no-op instead of null so the button does not turn gray.
      onPressed: isVerifying ? () {} : onPressed,
      child: isVerifying
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(context.tr('Verificando...')),
              ],
            )
          : Text(label ?? context.tr('Verificar')),
    );
  }
}

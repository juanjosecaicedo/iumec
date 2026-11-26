import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_hint_box.dart';
import '../otp/otp_submit_button.dart';

class TwoFactorFooter extends StatelessWidget {
  final bool useRecovery;
  final bool isVerifying;
  final VoidCallback? onSubmit;
  final VoidCallback? onToggleMode;

  const TwoFactorFooter({
    super.key,
    required this.useRecovery,
    required this.isVerifying,
    required this.onSubmit,
    required this.onToggleMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!useRecovery) ...[
          OtpHintBox(
            lead: context.tr('¿Sin acceso a tu app?'),
            text: context.tr('Usa uno de los códigos de recuperación que guardaste al activar la verificación.'),
          ),
          const SizedBox(height: 20),
        ],
        OtpSubmitButton(
          label: useRecovery ? context.tr('Entrar') : null,
          isVerifying: isVerifying,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const ValueKey('two_factor_toggle_mode'),
          onPressed: onToggleMode,
          child: Text(
            useRecovery
                ? context.tr('Usar la app autenticadora')
                : context.tr('Usar un código de recuperación'),
          ),
        ),
      ],
    );
  }
}

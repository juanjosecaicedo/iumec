import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_code_input.dart';
import '../otp/otp_meta_label.dart';
import 'two_factor_recovery_field.dart';

/// The field for the chosen method and the note under it.
class TwoFactorCodeEntry extends StatelessWidget {
  final bool useRecovery;
  final TextEditingController controller;
  final bool enabled;
  final bool hasError;
  final VoidCallback onSubmitted;

  const TwoFactorCodeEntry({
    super.key,
    required this.useRecovery,
    required this.controller,
    required this.enabled,
    required this.hasError,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (useRecovery)
          TwoFactorRecoveryField(
            controller: controller,
            enabled: enabled,
            hasError: hasError,
            onSubmitted: onSubmitted,
          )
        else
          OtpCodeInput(
            controller: controller,
            enabled: enabled,
            hasError:
                hasError && controller.text.length == OtpCodeInput.length,
            onSubmitted: onSubmitted,
          ),
        const SizedBox(height: 14),
        if (useRecovery)
          Text(
            context.tr('Después de entrar, genera códigos nuevos desde tu perfil.'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 13,
              height: 1.2,
            ),
          )
        else
          OtpMetaLabel(text: context.tr('El código cambia cada 30 s')),
      ],
    );
  }
}

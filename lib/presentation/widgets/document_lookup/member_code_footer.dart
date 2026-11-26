import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_hint_box.dart';
import '../otp/otp_submit_button.dart';

class MemberCodeFooter extends StatelessWidget {
  final bool isVerifying;
  final VoidCallback? onSubmit;

  const MemberCodeFooter({
    super.key,
    required this.isVerifying,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OtpHintBox(
          lead: context.tr('¿No te llegó?'),
          text: context.tr('Revisa spam o promociones. El correo viene de IUMEC.'),
        ),
        const SizedBox(height: 20),
        OtpSubmitButton(isVerifying: isVerifying, onPressed: onSubmit),
      ],
    );
  }
}

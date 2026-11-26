import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_meta_label.dart';
import 'member_resend_button.dart';

/// How long the code lasts, next to the button that asks for another one.
class MemberCodeStatusRow extends StatelessWidget {
  final bool canResend;
  final VoidCallback onResend;

  const MemberCodeStatusRow({
    super.key,
    required this.canResend,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OtpMetaLabel(text: context.tr('Vence en 10 min')),
        MemberResendButton(enabled: canResend, onResend: onResend),
      ],
    );
  }
}

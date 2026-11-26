import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../login/login_feedback_widgets.dart';

/// 6-digit OTP input styled like the administrator 2FA code field.
class MemberOtpField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSubmitted;

  const MemberOtpField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('member_code_field'),
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 6,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        fontSize: 24,
        letterSpacing: 10,
        fontWeight: FontWeight.bold,
        fontFamily: 'monospace',
      ),
      decoration: twoFactorCodeDecoration(),
      onSubmitted: (_) => onSubmitted(),
    );
  }
}

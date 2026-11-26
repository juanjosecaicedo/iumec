import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Receives the typing for [OtpCodeInput] without drawing anything.
class OtpHiddenField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final int maxLength;
  final VoidCallback onSubmitted;

  const OtpHiddenField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.maxLength,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('otp_code_field'),
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: true,
      expands: true,
      maxLines: null,
      maxLength: maxLength,
      showCursor: false,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(color: Colors.transparent),
      // Digits are typed in order, so the cursor always stays at the end.
      onTap: () => controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      ),
      onSubmitted: (_) => onSubmitted(),
      decoration: const InputDecoration(
        counterText: '',
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
      ),
    );
  }
}

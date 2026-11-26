import 'package:material_ui/material_ui.dart';
import 'otp_digit_box.dart';
import 'otp_hidden_field.dart';

/// 6 digit code drawn as two groups of boxes over a single invisible field,
/// so pasting and one-time-code autofill keep working.
class OtpCodeInput extends StatefulWidget {
  static const length = 6;

  final TextEditingController controller;
  final bool enabled;
  final bool hasError;
  final VoidCallback onSubmitted;

  const OtpCodeInput({
    super.key,
    required this.controller,
    required this.enabled,
    required this.hasError,
    required this.onSubmitted,
  });

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Widget _boxes() {
    final code = widget.controller.text;
    final cursor = widget.enabled && _focus.hasFocus ? code.length : -1;
    return Row(
      children: [
        for (var i = 0; i < OtpCodeInput.length; i++) ...[
          if (i == OtpCodeInput.length ~/ 2)
            Container(
              width: 10,
              height: 2,
              margin: const EdgeInsets.only(left: 7),
              color: Theme.of(context).colorScheme.outline,
            ),
          if (i > 0) const SizedBox(width: 7),
          Expanded(
            child: OtpDigitBox(
              digit: i < code.length ? code[i] : '',
              isActive: i == cursor,
              hasError: widget.hasError,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([widget.controller, _focus]),
          builder: (context, _) => _boxes(),
        ),
        Positioned.fill(
          child: OtpHiddenField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.enabled,
            maxLength: OtpCodeInput.length,
            onSubmitted: widget.onSubmitted,
          ),
        ),
      ],
    );
  }
}

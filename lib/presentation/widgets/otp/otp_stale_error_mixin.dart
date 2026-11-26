import 'package:material_ui/material_ui.dart';
import 'otp_code_input.dart';

/// Owns the code being typed. An error stops being shown as soon as the code
/// it refers to is edited.
mixin OtpStaleErrorMixin<T extends StatefulWidget> on State<T> {
  final code = TextEditingController();
  String _lastText = '';
  bool isErrorStale = false;

  bool get isCodeComplete => code.text.length == OtpCodeInput.length;

  @override
  void initState() {
    super.initState();
    code.addListener(_onCodeChanged);
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  void _onCodeChanged() {
    // The controller also notifies when only the cursor moves.
    if (code.text == _lastText) return;
    _lastText = code.text;
    setState(() => isErrorStale = true);
  }

  /// Call when sending a request, so its error is shown.
  void expectNewError() => setState(() => isErrorStale = false);
}

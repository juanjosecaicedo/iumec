import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Counts down before another code can be asked for.
class MemberResendButton extends StatefulWidget {
  final bool enabled;
  final VoidCallback onResend;

  const MemberResendButton({
    super.key,
    required this.enabled,
    required this.onResend,
  });

  @override
  State<MemberResendButton> createState() => _MemberResendButtonState();
}

class _MemberResendButtonState extends State<MemberResendButton> {
  static const _resendWait = 60;
  Timer? _timer;
  int _secondsLeft = _resendWait;

  @override
  void initState() {
    super.initState();
    _startWait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startWait() {
    _timer?.cancel();
    _secondsLeft = _resendWait;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _resend() {
    widget.onResend();
    setState(_startWait);
  }

  @override
  Widget build(BuildContext context) {
    final isWaiting = _secondsLeft > 0;
    final time =
        '${_secondsLeft ~/ 60}:${'${_secondsLeft % 60}'.padLeft(2, '0')}';

    return TextButton.icon(
      key: const ValueKey('member_code_resend'),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: !isWaiting && widget.enabled ? _resend : null,
      icon: isWaiting ? null : const Icon(Icons.refresh, size: 18),
      label: Text(
        isWaiting
            ? '${context.tr('Reenviar en')} $time'
            : context.tr('Reenviar código'),
      ),
    );
  }
}

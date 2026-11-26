import 'package:material_ui/material_ui.dart';
import '../../providers/auth_provider.dart';
import '../otp/otp_error_banner.dart';
import '../otp/otp_identity_chip.dart';
import '../otp/otp_page_layout.dart';
import '../otp/otp_stale_error_mixin.dart';
import 'two_factor_code_entry.dart';
import 'two_factor_footer.dart';
import 'two_factor_header.dart';

/// Second step of the administrator sign-in: an authenticator app code, or
/// one of the single-use recovery codes.
class TwoFactorView extends StatefulWidget {
  final AuthProvider auth;
  final void Function(String code, {required bool isRecoveryCode}) onSubmit;

  const TwoFactorView({super.key, required this.auth, required this.onSubmit});

  @override
  State<TwoFactorView> createState() => _TwoFactorViewState();
}

class _TwoFactorViewState extends State<TwoFactorView> with OtpStaleErrorMixin {
  bool _useRecovery = false;

  bool get _isReady =>
      _useRecovery ? code.text.trim().isNotEmpty : isCodeComplete;

  void _submit() {
    if (!_isReady || widget.auth.status == AuthStatus.authenticating) return;
    expectNewError();
    widget.onSubmit(code.text.trim(), isRecoveryCode: _useRecovery);
  }

  void _toggleMode() {
    code.clear();
    widget.auth.clearError();
    setState(() => _useRecovery = !_useRecovery);
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    final isVerifying = auth.status == AuthStatus.authenticating;
    final error = isErrorStale ? null : auth.errorMessage;
    return OtpPageLayout(
      footer: [
        TwoFactorFooter(
          useRecovery: _useRecovery,
          isVerifying: isVerifying,
          onSubmit: _isReady ? _submit : null,
          onToggleMode: isVerifying ? null : _toggleMode,
        ),
      ],
      children: [
        TwoFactorHeader(useRecovery: _useRecovery),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OtpIdentityChip(
            icon: Icons.person_outline,
            label: auth.pendingEmail ?? '',
            onChange: isVerifying ? null : auth.cancel2Fa,
          ),
        ),
        const SizedBox(height: 28),
        TwoFactorCodeEntry(
          useRecovery: _useRecovery,
          controller: code,
          enabled: !isVerifying,
          hasError: error != null,
          onSubmitted: _submit,
        ),
        if (error != null) ...[
          const SizedBox(height: 14),
          OtpErrorBanner(message: error),
        ],
      ],
    );
  }
}

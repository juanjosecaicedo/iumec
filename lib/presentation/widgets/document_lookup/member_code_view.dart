import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_code_input.dart';
import '../otp/otp_error_banner.dart';
import '../otp/otp_header.dart';
import '../otp/otp_identity_chip.dart';
import '../otp/otp_page_layout.dart';
import '../otp/otp_stale_error_mixin.dart';
import 'member_code_footer.dart';
import 'member_code_status_row.dart';
import 'member_document_mask.dart';

/// Second sign-in step: the 6 digit code sent to the member's email.
class MemberCodeView extends StatefulWidget {
  final String documentNumber;
  final bool isLoading;
  final String? error;
  final ValueChanged<String> onSubmit;
  final VoidCallback onResend;
  final VoidCallback onChangeDocument;

  const MemberCodeView({
    super.key,
    required this.documentNumber,
    required this.isLoading,
    required this.error,
    required this.onSubmit,
    required this.onResend,
    required this.onChangeDocument,
  });

  @override
  State<MemberCodeView> createState() => _MemberCodeViewState();
}

class _MemberCodeViewState extends State<MemberCodeView>
    with OtpStaleErrorMixin {
  /// Loading can mean verifying or resending; only the first is announced.
  bool _isResending = false;

  void _submit() {
    if (!isCodeComplete || widget.isLoading) return;
    _isResending = false;
    expectNewError();
    widget.onSubmit(code.text);
  }

  void _resend() {
    _isResending = true;
    code.clear();
    expectNewError();
    widget.onResend();
  }

  @override
  Widget build(BuildContext context) {
    final error = isErrorStale ? null : widget.error;
    return OtpPageLayout(
      footer: [
        MemberCodeFooter(
          isVerifying: widget.isLoading && !_isResending,
          onSubmit: isCodeComplete && !widget.isLoading ? _submit : null,
        ),
      ],
      children: [
        OtpHeader(
          icon: Icons.mail_outline,
          title: context.tr('Revisa tu correo'),
          subtitle: context.tr('Si el documento tiene un correo registrado, te enviamos un código de 6 dígitos.'),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OtpIdentityChip(
            icon: Icons.badge_outlined,
            label: '${context.tr('Documento')} ${maskDocument(widget.documentNumber)}',
            onChange: widget.isLoading ? null : widget.onChangeDocument,
          ),
        ),
        const SizedBox(height: 28),
        OtpCodeInput(
          controller: code,
          enabled: !widget.isLoading,
          hasError: error != null && isCodeComplete,
          onSubmitted: _submit,
        ),
        if (error != null) ...[
          const SizedBox(height: 14),
          OtpErrorBanner(message: error),
        ],
        const SizedBox(height: 8),
        MemberCodeStatusRow(canResend: !widget.isLoading, onResend: _resend),
      ],
    );
  }
}

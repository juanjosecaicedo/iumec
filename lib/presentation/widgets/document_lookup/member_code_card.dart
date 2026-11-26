import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'document_lookup_error_banner.dart';

/// Second sign-in step: the 6 digit code sent to the member's email.
class MemberCodeCard extends StatefulWidget {
  final bool isLoading;
  final String? error;
  final ValueChanged<String> onSubmit;
  final VoidCallback onResend;
  final VoidCallback onChangeDocument;

  const MemberCodeCard({
    super.key,
    required this.isLoading,
    required this.error,
    required this.onSubmit,
    required this.onResend,
    required this.onChangeDocument,
  });

  @override
  State<MemberCodeCard> createState() => _MemberCodeCardState();
}

class _MemberCodeCardState extends State<MemberCodeCard> {
  /// The server accepts one code request per minute for a document.
  static const _resendWait = 60;

  final _code = TextEditingController();
  Timer? _timer;
  int _secondsToResend = _resendWait;

  @override
  void initState() {
    super.initState();
    _startResendWait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startResendWait() {
    _timer?.cancel();
    _secondsToResend = _resendWait;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsToResend--);
      if (_secondsToResend <= 0) timer.cancel();
    });
  }

  void _submit() {
    final code = _code.text.trim();
    if (code.length == 6 && !widget.isLoading) widget.onSubmit(code);
  }

  void _resend() {
    _code.clear();
    widget.onResend();
    setState(_startResendWait);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canResend = _secondsToResend <= 0 && !widget.isLoading;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(
              'Si el documento está registrado con un correo, te enviamos un código. Vence en 10 minutos.',
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('member_code_field'),
            controller: _code,
            enabled: !widget.isLoading,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Código'),
              hint: '000000',
              icon: Icons.lock_outline,
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.error != null) ...[
            const SizedBox(height: 10),
            DocumentLookupErrorBanner(error: widget.error!),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('member_code_submit'),
            onPressed: widget.isLoading ? null : _submit,
            child: widget.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.tr('Verificar')),
          ),
          TextButton(
            key: const ValueKey('member_code_resend'),
            onPressed: canResend ? _resend : null,
            child: Text(
              _secondsToResend > 0
                  ? '${context.tr('Reenviar código')} ($_secondsToResend s)'
                  : context.tr('Reenviar código'),
            ),
          ),
          TextButton(
            onPressed: widget.isLoading ? null : widget.onChangeDocument,
            child: Text(context.tr('Cambiar documento')),
          ),
        ],
      ),
    );
  }
}

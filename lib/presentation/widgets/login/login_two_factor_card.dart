import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../../design_system.dart';
import '../../providers/auth_provider.dart';
import 'login_card_shell.dart';
import 'login_feedback_widgets.dart';
import 'login_submit_button.dart';

import '../../../core/l10n/app_strings.dart';
class LoginTwoFactorCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController totpController;
  final AuthProvider auth;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  const LoginTwoFactorCard({
    super.key,
    required this.formKey,
    required this.totpController,
    required this.auth,
    required this.isLoading,
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return LoginCardShell(
      formKey: formKey,
      icon: Icons.shield_outlined,
      iconColor: LuminaFaithDesignSystem.textPrimary,
      title: context.tr('Código de Seguridad (2FA)'),
      subtitle:
          context.tr('Ingresa el código temporal de 6 dígitos generado por tu aplicación autenticadora (Google Authenticator, Microsoft Authenticator o Authy).'),
      children: [
        const SizedBox(height: 4),
        TextFormField(
          controller: totpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontSize: 24,
            letterSpacing: 10,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
          validator: (v) => (v == null || v.trim().length != 6)
              ? 'Ingresa los 6 dígitos'
              : null,
          onFieldSubmitted: (_) => onSubmit(),
          decoration: twoFactorCodeDecoration(),
        ),
        if (auth.errorMessage != null) ...[
          const SizedBox(height: 10),
          LoginErrorContainer(message: auth.errorMessage!),
        ],
        const SizedBox(height: 20),
        LoginSubmitButton(
          label: context.tr('Verificar Código 2FA'),
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: onCancel,
            icon: Icon(
              Icons.arrow_back,
              size: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            label: Text(
              context.tr('Cancelar y volver al login'),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

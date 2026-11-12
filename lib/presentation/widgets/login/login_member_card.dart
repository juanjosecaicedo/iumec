import 'package:flutter/material.dart';
import '../../../design_system.dart';
import 'login_card_shell.dart';
import 'login_feedback_widgets.dart';
import 'login_submit_button.dart';

class LoginMemberCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController docController;
  final bool loading;
  final String? error;
  final VoidCallback onSubmit;

  const LoginMemberCard({
    super.key,
    required this.formKey,
    required this.docController,
    required this.loading,
    required this.error,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return LoginCardShell(
      formKey: formKey,
      icon: Icons.badge_outlined,
      title: 'Identificación por Cédula',
      titleColor: LuminaFaithDesignSystem.primary,
      subtitle:
          'No necesitas contraseña. Ingresa tu número de documento para consultar tus citas, asistencias y voluntariado.',
      children: [
        TextFormField(
          controller: docController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onSubmit(),
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: 'Número de Documento',
            hint: '1020456789',
            icon: Icons.numbers_outlined,
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: LuminaFaithDesignSystem.error,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  error!,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        LoginSubmitButton(
          label: 'Consultar mi Perfil',
          isLoading: loading,
          onPressed: onSubmit,
          backgroundColor: LuminaFaithDesignSystem.primaryContainer,
          foregroundColor: const Color(0xFF082100),
        ),
        const SizedBox(height: 16),
        const LoginRegisterPrompt(),
      ],
    );
  }
}

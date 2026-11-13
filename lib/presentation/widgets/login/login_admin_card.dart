import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../providers/auth_provider.dart';
import 'login_card_shell.dart';
import 'login_feedback_widgets.dart';
import 'login_submit_button.dart';

import '../../../core/l10n/app_strings.dart';
class LoginAdminCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final AuthProvider auth;
  final bool isLoading;
  final VoidCallback onSubmit;

  const LoginAdminCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.auth,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return LoginCardShell(
      formKey: formKey,
      icon: Icons.admin_panel_settings_outlined,
      title: context.tr('Ingreso Administrativo (Pastores y Staff)'),
      subtitle:
          context.tr('Acceso para visualizar estadísticas de miembros, reportes de crecimiento y configuración.'),
      children: [
        TextFormField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'El correo es requerido';
            if (!RegExp(
              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
            ).hasMatch(v.trim())) {
              return 'Correo inválido';
            }
            return null;
          },
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Correo Electrónico'),
            hint: 'pastor@iumec.org',
            icon: Icons.mail_outline,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: passwordController,
          obscureText: obscurePassword,
          validator: (v) =>
              (v == null || v.isEmpty) ? 'La contraseña es requerida' : null,
          onFieldSubmitted: (_) => onSubmit(),
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Contraseña'),
            icon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: onToggleObscure,
            ),
          ),
        ),
        if (auth.status == AuthStatus.error) ...[
          const SizedBox(height: 10),
          LoginErrorContainer(
            message: auth.errorMessage ?? 'Error de autenticación',
          ),
        ],
        const SizedBox(height: 20),
        LoginSubmitButton(
          label: context.tr('Iniciar Sesión como Administrador'),
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

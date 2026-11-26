import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/auth_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/document_lookup_screen.dart';
import '../../../core/l10n/app_strings.dart';

Future<void> submitAdminLogin(
  BuildContext context, {
  required GlobalKey<FormState> formKey,
  required String email,
  required String password,
}) async {
  if (!formKey.currentState!.validate()) return;
  final auth = context.read<AuthProvider>();
  final success = await auth.login(email.trim(), password);
  if (success && context.mounted) {
    _showWelcome(
      context,
      '¡Bienvenido de nuevo, ${auth.user?.name ?? 'Administrador'}!',
    );
    Navigator.of(context).pop();
  }
}

Future<void> submitTwoFactorLogin(
  BuildContext context, {
  required GlobalKey<FormState> formKey,
  required TextEditingController totpCtrl,
}) async {
  if (!formKey.currentState!.validate()) return;
  final auth = context.read<AuthProvider>();
  final success = await auth.verify2Fa(totpCtrl.text.trim());
  if (success && context.mounted) {
    totpCtrl.clear();
    _showWelcome(
      context,
      '¡Autenticación 2FA exitosa! Bienvenido, ${auth.user?.name ?? 'Administrador'}.',
    );
    Navigator.of(context).pop();
  }
}

Future<String?> lookupMemberLogin(
  BuildContext context, {
  required String doc,
}) async {
  final session = sl<MemberSessionProvider>();
  await session.lookup(doc);
  if (!context.mounted) return null;
  if (session.codeRequestedFor != null) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (codeContext) => DocumentLookupScreen(
          session: session,
          title: codeContext.tr('Revisa tu correo'),
          subtitle: codeContext.tr('Escribe el código para iniciar sesión.'),
          onIdentified: () => Navigator.of(codeContext).pop(),
        ),
      ),
    );
    if (!context.mounted) return null;
    if (!session.isIdentified) {
      // Leaving the code screen abandons this attempt.
      session.cancelCode();
      return null;
    }
  }
  if (session.isIdentified && session.profile != null) {
    _showWelcome(
      context,
      '¡Hola, ${session.profile!.fullName}! Sesión de miembro iniciada.',
    );
    Navigator.of(context).pop();
    return null;
  }
  return session.error ?? 'No se encontró un miembro con este documento.';
}

void _showWelcome(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../otp/otp_header.dart';

/// Title and instructions for the chosen verification method.
class TwoFactorHeader extends StatelessWidget {
  final bool useRecovery;

  const TwoFactorHeader({super.key, required this.useRecovery});

  @override
  Widget build(BuildContext context) {
    if (useRecovery) {
      return OtpHeader(
        icon: Icons.vpn_key_outlined,
        title: context.tr('Código de recuperación'),
        subtitle: context.tr('Escribe uno de los códigos que guardaste. Cada código solo funciona una vez.'),
      );
    }
    return OtpHeader(
      icon: Icons.verified_user_outlined,
      title: context.tr('Verificación en dos pasos'),
      subtitle: context.tr('Abre tu app autenticadora y escribe el código de 6 dígitos que aparece para IUMEC.'),
    );
  }
}

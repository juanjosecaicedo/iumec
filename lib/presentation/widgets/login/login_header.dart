import 'package:material_ui/material_ui.dart';
import '../../providers/auth_provider.dart';

PreferredSizeWidget buildLoginAppBar(
  BuildContext context,
  AuthProvider auth,
  Color foregroundColor,
) {
  return AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    foregroundColor: foregroundColor,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => auth.isTwoFactorRequired
          ? auth.cancel2Fa()
          : Navigator.of(context).maybePop(),
    ),
  );
}

class LoginHeader extends StatelessWidget {
  final bool is2FaRequired;

  const LoginHeader({super.key, required this.is2FaRequired});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Icon(
              is2FaRequired ? Icons.security_rounded : Icons.person_outline,
              color: cs.onSurface,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          is2FaRequired ? 'Verificación 2FA' : 'Acceso & Perfil',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          is2FaRequired
              ? 'Protección de dos factores requerida'
              : 'Selecciona tu modalidad según tu rol en la iglesia',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

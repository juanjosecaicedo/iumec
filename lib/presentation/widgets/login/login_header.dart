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
  const LoginHeader({super.key});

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
            child: Icon(Icons.person_outline, color: cs.onSurface, size: 28),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Acceso & Perfil',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecciona tu modalidad según tu rol en la iglesia',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

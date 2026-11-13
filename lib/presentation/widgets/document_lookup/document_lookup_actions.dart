import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../screens/login_screen.dart';

import '../../../core/l10n/app_strings.dart';
class DocumentLookupActions extends StatelessWidget {
  final bool isLoading;
  final bool rateLimited;
  final int cooldownSeconds;
  final VoidCallback onSubmit;

  const DocumentLookupActions({
    super.key,
    required this.isLoading,
    required this.rateLimited,
    required this.cooldownSeconds,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LuminaFaithDesignSystem.primaryContainer,
              foregroundColor: const Color(0xFF082100),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: (isLoading || rateLimited) ? null : onSubmit,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF082100),
                    ),
                  )
                : Text(
                    rateLimited ? 'Espera $cooldownSeconds s...' : 'Continuar',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        TextButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const LoginScreen(initialMode: AuthMode.admin),
            ),
          ),
          icon: Icon(
            Icons.admin_panel_settings_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          label: Text(
            context.tr('¿Eres pastor / administrador? Iniciar sesión'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

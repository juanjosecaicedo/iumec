import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../screens/registration_screen.dart';

import '../../../core/l10n/app_strings.dart';
class LoginErrorContainer extends StatelessWidget {
  final String message;
  const LoginErrorContainer({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: 16,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoginRegisterPrompt extends StatelessWidget {
  const LoginRegisterPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            context.tr('¿Aún no estás registrado? '),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const RegistrationScreen()),
            ),
            child: Text(
              context.tr('Regístrate aquí'),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration twoFactorCodeDecoration() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: LuminaFaithDesignSystem.divider),
  );
  return InputDecoration(
    counterText: '',
    hintText: '000000',
    hintStyle: TextStyle(
      fontSize: 22,
      letterSpacing: 8,
      color: LuminaFaithDesignSystem.textSecondary,
      fontFamily: 'monospace',
    ),
    filled: true,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: LuminaFaithDesignSystem.primary, width: 1.5),
    ),
  );
}

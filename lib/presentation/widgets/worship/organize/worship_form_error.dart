import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Red message under the fields of a form.
class WorshipFormError extends StatelessWidget {
  final String message;
  const WorshipFormError(this.message, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      context.tr(message),
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

/// The full-width "Guardar" button that closes a form.
class WorshipFormSaveButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const WorshipFormSaveButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: FilledButton(
      onPressed: onPressed,
      child: Text(context.tr('Guardar')),
    ),
  );
}

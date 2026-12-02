import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Optional error line and full-width submit button for template bottom sheets.
class WorshipSheetSubmit extends StatelessWidget {
  final String label;
  final String? error;
  final VoidCallback? onPressed;

  const WorshipSheetSubmit({
    super.key,
    required this.label,
    this.error,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            context.tr(error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed: onPressed,
          child: Text(context.tr(label)),
        ),
      ),
    ],
  );
}

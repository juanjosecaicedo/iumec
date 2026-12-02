import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Title of a filter sheet with "Quitar filtro" when [onClear] is given.
class SongFilterSheetHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onClear;

  const SongFilterSheetHeader({super.key, required this.title, this.onClear});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        if (onClear != null)
          TextButton(
            onPressed: onClear,
            child: Text(context.tr('Quitar filtro')),
          ),
      ],
    );
  }
}

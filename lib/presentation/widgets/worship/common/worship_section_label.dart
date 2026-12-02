import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Small uppercase heading that groups rows of a list.
class WorshipSectionLabel extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;

  const WorshipSectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(0, 16, 0, 4),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        context.tr(text).toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.7,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

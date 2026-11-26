import 'package:material_ui/material_ui.dart';

/// Small clock note under the code, such as when it expires.
class OtpMetaLabel extends StatelessWidget {
  final String text;

  const OtpMetaLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.schedule,
          size: 15,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall!.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

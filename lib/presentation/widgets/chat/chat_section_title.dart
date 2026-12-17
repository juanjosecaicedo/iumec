import 'package:material_ui/material_ui.dart';

class ChatSectionTitle extends StatelessWidget {
  final String text;
  final EdgeInsets padding;

  const ChatSectionTitle(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 6),
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

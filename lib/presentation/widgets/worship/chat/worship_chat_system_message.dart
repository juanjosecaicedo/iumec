import 'package:material_ui/material_ui.dart';

/// An automatic notice ("Lucía Pardo rechazó Coros"): a grey centered pill.
class WorshipChatSystemMessage extends StatelessWidget {
  final String text;
  const WorshipChatSystemMessage(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Who is already in (filled chips) and who was just invited (dashed chips).
class FriendSelectedBox extends StatelessWidget {
  final String title;
  final String count;
  final List<String> members;
  final List<String> pending;
  final String emptyText;

  const FriendSelectedBox({
    super.key,
    required this.title,
    required this.count,
    required this.members,
    required this.pending,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget chip(String label, {required bool filled}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: filled ? cs.primaryContainer : cs.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: filled ? cs.primaryContainer : cs.outline),
          ),
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: filled ? cs.primary : cs.onSurfaceVariant)),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(border: Border.all(color: cs.outlineVariant), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
          Text(count, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        ]),
        const SizedBox(height: 10),
        if (members.isEmpty && pending.isEmpty)
          Text(emptyText, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))
        else
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final m in members) chip(m, filled: true),
            for (final p in pending) chip(p, filled: false),
          ]),
      ]),
    );
  }
}

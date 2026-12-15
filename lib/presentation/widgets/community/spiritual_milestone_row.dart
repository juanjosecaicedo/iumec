import 'package:material_ui/material_ui.dart';

/// One step of faith: a check when [done], a dashed empty circle when not.
/// [SpiritualMilestoneRow.progress] shows a percentage bar instead.
class SpiritualMilestoneRow extends StatelessWidget {
  final bool done;
  final String title;
  final String? detail;
  final int? value;
  final bool isProgress;
  final bool isLast;

  const SpiritualMilestoneRow({super.key, required this.done, required this.title, this.detail, this.isLast = false})
      : value = null,
        isProgress = false;

  const SpiritualMilestoneRow.progress({super.key, required this.title, required this.value, this.detail, this.isLast = false})
      : done = false,
        isProgress = true;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = value;

    final Widget mark = isProgress
        ? CircleAvatar(radius: 14, backgroundColor: cs.primaryContainer,
            child: Icon(Icons.emoji_events_outlined, size: 15, color: cs.primary))
        : done
            ? CircleAvatar(radius: 14, backgroundColor: cs.onSurface, child: Icon(Icons.check, size: 15, color: cs.surface))
            : Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cs.outline, width: 1.5)),
              );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Semantics(
        label: isProgress ? null : (done ? '$title ✓' : title),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          mark,
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                      color: done || isProgress ? cs.onSurface : cs.onSurfaceVariant)),
                ),
                if (v != null) Text('$v %', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
              ]),
              if (isProgress && v != null) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(minHeight: 6, value: v / 100, backgroundColor: cs.surfaceContainer),
                ),
              ],
              if (detail != null && detail!.trim().isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(detail!, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

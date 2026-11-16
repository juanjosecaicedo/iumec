import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../../domain/entities/reading_plan.dart';
import '../providers/reading_plans_provider.dart';

class ReadingPlanDayReaderScreen extends StatefulWidget {
  final ReadingPlan plan;
  final ReadingPlanDay day;
  final int memberId;
  const ReadingPlanDayReaderScreen({
    super.key,
    required this.plan,
    required this.day,
    required this.memberId,
  });

  @override
  State<ReadingPlanDayReaderScreen> createState() =>
      _ReadingPlanDayReaderScreenState();
}

class _ReadingPlanDayReaderScreenState
    extends State<ReadingPlanDayReaderScreen> {
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(
      text: widget.plan.notesByDay['${widget.day.id}'] ?? '',
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _complete(ReadingPlansProvider p) async {
    final ok = await p.completeDay(
      readingPlanId: widget.plan.id,
      dayId: widget.day.id,
      memberId: widget.memberId,
      personalNote: _noteCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Día completado'))),
      );
      Navigator.of(context).pop();
    } else if (p.actionError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(p.actionError!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReadingPlansProvider>();
    final d = widget.day;
    final done = widget.plan.completedDayIds.contains(d.id);
    return Scaffold(
      appBar: AppBar(title: Text('${context.tr('Día')} ${d.dayNumber}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(d.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(d.scriptureReference, style: const TextStyle(fontWeight: FontWeight.w600, color: LuminaFaithDesignSystem.primary)),
          const SizedBox(height: 16),
          Text(d.devotionalContent, style: const TextStyle(fontSize: 15, height: 1.5)),
          if (d.reflectionQuestion?.isNotEmpty ?? false) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(12)),
              child: Text(d.reflectionQuestion!, style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: InputDecoration(labelText: context.tr('Nota personal (opcional)'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: p.submitting || !widget.plan.isEnrolled ? null : () => _complete(p),
            icon: Icon(done ? Icons.check_circle : Icons.check),
            label: Text(done ? context.tr('Actualizar Nota') : context.tr('Completar Día')),
          ),
        ],
      ),
    );
  }
}

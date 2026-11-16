import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/small_group.dart';
import '../../providers/small_groups_provider.dart';

class RecordSmallGroupSessionSheet extends StatefulWidget {
  final SmallGroup group;
  final int memberId;
  const RecordSmallGroupSessionSheet({
    super.key,
    required this.group,
    required this.memberId,
  });

  @override
  State<RecordSmallGroupSessionSheet> createState() =>
      _RecordSmallGroupSessionSheetState();
}

class _RecordSmallGroupSessionSheetState
    extends State<RecordSmallGroupSessionSheet> {
  final _topicCtrl = TextEditingController();
  final _visitorsCtrl = TextEditingController(text: '0');
  late final Map<int, bool> _present;

  @override
  void initState() {
    super.initState();
    _present = {
      for (final m in widget.group.members.where((e) => e.isActive))
        m.memberId: true,
    };
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _visitorsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_topicCtrl.text.trim().isEmpty) return;
    final p = context.read<SmallGroupsProvider>();
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final ok = await p.recordSession(RecordSmallGroupSessionParams(
      smallGroupId: widget.group.id,
      memberId: widget.memberId,
      date: date,
      topic: _topicCtrl.text.trim(),
      visitorsCount: int.tryParse(_visitorsCtrl.text.trim()) ?? 0,
      attendances: [
        for (final e in _present.entries)
          {'member_id': e.key, 'present': e.value},
      ],
    ));
    if (!mounted) return;
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<SmallGroupsProvider>().submitting;
    final active = widget.group.members.where((m) => m.isActive).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('Registrar Sesión'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
                controller: _topicCtrl,
                decoration: InputDecoration(labelText: context.tr('Tema'), border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(
                controller: _visitorsCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: context.tr('Visitantes'), border: const OutlineInputBorder())),
            for (final m in active)
              CheckboxListTile(
                title: Text(m.fullName),
                value: _present[m.memberId] ?? true,
                onChanged: (v) => setState(() => _present[m.memberId] = v ?? true),
              ),
            const SizedBox(height: 10),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary),
              onPressed: submitting ? null : _submit,
              child: Text(context.tr('Guardar Sesión')),
            ),
          ],
        ),
      ),
    );
  }
}

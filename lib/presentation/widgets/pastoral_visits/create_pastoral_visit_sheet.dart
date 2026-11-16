import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/pastoral_visit.dart';
import '../../providers/pastoral_visits_provider.dart';

class CreatePastoralVisitSheet extends StatefulWidget {
  final int memberId;
  const CreatePastoralVisitSheet({super.key, required this.memberId});

  @override
  State<CreatePastoralVisitSheet> createState() =>
      _CreatePastoralVisitSheetState();
}

class _CreatePastoralVisitSheetState extends State<CreatePastoralVisitSheet> {
  final _notesCtrl = TextEditingController();
  String _visitType = 'home_visit';
  String _reason = 'requested';

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final p = context.read<PastoralVisitsProvider>();
    final ok = await p.createVisit(CreatePastoralVisitParams(
      memberId: widget.memberId,
      visitType: _visitType,
      reason: _reason,
      notes: _notesCtrl.text.trim(),
    ));
    if (!mounted) return;
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<PastoralVisitsProvider>().submitting;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('Solicitar Visita Pastoral'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _visitType,
              decoration: InputDecoration(
                  labelText: context.tr('Tipo de visita'),
                  border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'home_visit', child: Text(context.tr('Visita Domiciliaria'))),
                DropdownMenuItem(value: 'hospital', child: Text(context.tr('Visita Hospitalaria'))),
                DropdownMenuItem(value: 'phone_call', child: Text(context.tr('Llamada Pastoral'))),
                DropdownMenuItem(value: 'counseling', child: Text(context.tr('Consejería'))),
              ],
              onChanged: (v) => setState(() => _visitType = v ?? 'home_visit'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _reason,
              decoration: InputDecoration(
                  labelText: context.tr('Motivo'),
                  border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'requested', child: Text(context.tr('Solicitud personal'))),
                DropdownMenuItem(value: 'illness', child: Text(context.tr('Salud / Enfermedad'))),
                DropdownMenuItem(value: 'bereavement', child: Text(context.tr('Duelo / Consuelo'))),
                DropdownMenuItem(value: 'other', child: Text(context.tr('Otro'))),
              ],
              onChanged: (v) => setState(() => _reason = v ?? 'requested'),
            ),
            const SizedBox(height: 12),
            TextField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                    labelText: context.tr('Nota (opcional)'),
                    border: const OutlineInputBorder())),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: LuminaFaithDesignSystem.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: submitting ? null : _submit,
              child: Text(context.tr('Solicitar Visita')),
            ),
          ],
        ),
      ),
    );
  }
}

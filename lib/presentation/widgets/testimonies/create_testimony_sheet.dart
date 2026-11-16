import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/testimony.dart';
import '../../providers/testimonies_provider.dart';

class CreateTestimonySheet extends StatefulWidget {
  final int memberId;
  const CreateTestimonySheet({super.key, required this.memberId});

  @override
  State<CreateTestimonySheet> createState() => _CreateTestimonySheetState();
}

class _CreateTestimonySheetState extends State<CreateTestimonySheet> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String _category = 'answered_prayer';
  bool _isAnonymous = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      return;
    }
    final p = context.read<TestimoniesProvider>();
    final ok = await p.createTestimony(CreateTestimonyParams(
      memberId: widget.memberId,
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      category: _category,
      isAnonymous: _isAnonymous,
    ));
    if (!mounted) return;
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<TestimoniesProvider>().submitting;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('Compartir Testimonio'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                    labelText: context.tr('Título'),
                    border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(
                controller: _contentCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                    labelText: context.tr('Testimonio'),
                    border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                  labelText: context.tr('Categoría'),
                  border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'answered_prayer', child: Text(context.tr('Oración respondida'))),
                DropdownMenuItem(value: 'healing', child: Text(context.tr('Sanidad'))),
                DropdownMenuItem(value: 'provision', child: Text(context.tr('Provisión'))),
                DropdownMenuItem(value: 'family', child: Text(context.tr('Familia'))),
                DropdownMenuItem(value: 'other', child: Text(context.tr('Otro'))),
              ],
              onChanged: (v) => setState(() => _category = v ?? 'other'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Publicar como anónimo')),
              value: _isAnonymous,
              onChanged: (v) => setState(() => _isAnonymous = v),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: LuminaFaithDesignSystem.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: submitting ? null : _submit,
              child: Text(context.tr('Enviar Testimonio')),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

Future<(String, String)?> showAddFamilyMemberDialog(BuildContext context) {
  final docCtrl = TextEditingController();
  var relationship = 'spouse';

  return showDialog<(String, String)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.tr('Agregar Familiar')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: docCtrl,
              decoration: InputDecoration(
                labelText: ctx.tr('Número de documento'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: relationship,
              decoration: InputDecoration(
                labelText: ctx.tr('Parentesco'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'spouse', child: Text(ctx.tr('Cónyuge'))),
                DropdownMenuItem(value: 'child', child: Text(ctx.tr('Hijo/a'))),
                DropdownMenuItem(value: 'parent', child: Text(ctx.tr('Padre/Madre'))),
                DropdownMenuItem(value: 'sibling', child: Text(ctx.tr('Hermano/a'))),
                DropdownMenuItem(value: 'other', child: Text(ctx.tr('Otro'))),
              ],
              onChanged: (v) => setState(() => relationship = v ?? 'other'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(ctx.tr('Cancelar')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: LuminaFaithDesignSystem.primary),
            onPressed: () {
              final doc = docCtrl.text.trim();
              if (doc.isNotEmpty) Navigator.of(ctx).pop((doc, relationship));
            },
            child: Text(ctx.tr('Agregar')),
          ),
        ],
      ),
    ),
  );
}

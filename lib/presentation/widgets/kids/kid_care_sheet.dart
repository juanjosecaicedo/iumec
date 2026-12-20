import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_child.dart';
import '../../providers/kids_checkin_provider.dart';
import 'kids_error_text.dart';

/// Allergies and medical notes the teachers see while the child is in the room.
class KidCareSheet extends StatefulWidget {
  final KidChild child;
  final int memberId;
  const KidCareSheet({super.key, required this.child, required this.memberId});

  @override
  State<KidCareSheet> createState() => _KidCareSheetState();
}

class _KidCareSheetState extends State<KidCareSheet> {
  late final _allergies = TextEditingController(text: widget.child.allergies);
  late final _notes = TextEditingController(text: widget.child.medicalNotes);
  bool _saving = false;

  @override
  void dispose() {
    _allergies.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<KidsCheckinProvider>().updateCare(widget.memberId, widget.child.id,
          allergies: _allergies.text.trim().isEmpty ? null : _allergies.text.trim(),
          medicalNotes: _notes.text.trim().isEmpty ? null : _notes.text.trim());
      navigator.pop();
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.child.fullName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _allergies,
              maxLength: 255,
              decoration: InputDecoration(labelText: context.tr('Alergias'), hintText: context.tr('Ej.: maní, lactosa')),
            ),
            TextField(
              controller: _notes,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(labelText: context.tr('Notas médicas o de cuidado')),
            ),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(context.tr('Guardar')),
            ),
          ],
        ),
      ),
    );
  }
}

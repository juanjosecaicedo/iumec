import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/create_prayer_request_params.dart';
import '../../providers/prayer_requests_provider.dart';
import 'prayer_visibility_selector.dart';

class CreatePrayerRequestSheet extends StatefulWidget {
  final int memberId;
  const CreatePrayerRequestSheet({super.key, required this.memberId});

  @override
  State<CreatePrayerRequestSheet> createState() =>
      _CreatePrayerRequestSheetState();
}

class _CreatePrayerRequestSheetState extends State<CreatePrayerRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _visibility = 'public';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final p = context.read<PrayerRequestsProvider>();
    final created = await p.createRequest(CreatePrayerRequestParams(
      memberId: widget.memberId,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      visibility: _visibility,
    ));
    if (!mounted) return;
    if (created != null) {
      Navigator.of(context).pop(true);
    } else if (p.actionError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(p.actionError!)));
    }
  }

  Widget _field(TextEditingController ctrl, String label, String err,
      {int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
          labelText: context.tr(label), border: const OutlineInputBorder()),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? context.tr(err) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<PrayerRequestsProvider>().submitting;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('Nueva Petición de Oración'),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _field(_titleCtrl, 'Título', 'El título es obligatorio'),
              const SizedBox(height: 12),
              _field(_descCtrl, 'Descripción', 'La descripción es obligatoria', maxLines: 4),
              const SizedBox(height: 12),
              PrayerVisibilitySelector(value: _visibility, onChanged: (v) => setState(() => _visibility = v)),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: submitting ? null : _submit,
                child: submitting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(context.tr('Enviar Petición')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

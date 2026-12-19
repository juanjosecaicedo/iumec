import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/create_prayer_request_params.dart';
import '../../providers/prayer_requests_provider.dart';
import '../../providers/prayer_wall_provider.dart';
import 'prayer_category_selector.dart';
import 'prayer_text_field.dart';
import 'prayer_urgent_switch.dart';
import 'prayer_visibility_selector.dart';

class CreatePrayerRequestSheet extends StatefulWidget {
  final int memberId;
  const CreatePrayerRequestSheet({super.key, required this.memberId});

  @override
  State<CreatePrayerRequestSheet> createState() => _CreatePrayerRequestSheetState();
}

class _CreatePrayerRequestSheetState extends State<CreatePrayerRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _visibility = 'public';
  String _category = 'other';
  bool _urgent = false;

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
      category: _category,
      isUrgent: _urgent,
    ));
    if (!mounted) return;
    if (created != null) {
      Navigator.of(context).pop(true);
    } else if (p.actionError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.actionError!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<PrayerRequestsProvider>().submitting;
    final categories = sl<PrayerWallProvider>().settings.categories;
    const gap = SizedBox(height: 12);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('Nueva Petición de Oración'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              gap,
              PrayerTextField(controller: _titleCtrl, label: 'Título', requiredError: 'El título es obligatorio'),
              gap,
              PrayerTextField(
                  controller: _descCtrl,
                  label: 'Descripción',
                  requiredError: 'La descripción es obligatoria',
                  maxLines: 4),
              gap,
              PrayerCategorySelector(
                  categories: categories, value: _category, onChanged: (v) => setState(() => _category = v)),
              gap,
              PrayerVisibilitySelector(value: _visibility, onChanged: (v) => setState(() => _visibility = v)),
              gap,
              PrayerUrgentSwitch(value: _urgent, onChanged: (v) => setState(() => _urgent = v)),
              gap,
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: submitting ? null : _submit,
                child: submitting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.tr('Enviar Petición')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

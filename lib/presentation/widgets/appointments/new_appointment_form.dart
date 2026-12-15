import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/new_appointment_provider.dart';
import '../new_appointment/appointment_actions.dart';
import '../new_appointment/appointment_categories_error.dart';
import '../new_appointment/appointment_form_helpers.dart';
import 'appointment_category_picker.dart';
import 'appointment_date_strip.dart';
import 'appointment_form_section.dart';
import 'appointment_slot_grid.dart';
import 'appointment_submit_bar.dart';
import 'appointment_type_picker.dart';

/// Booking in four steps plus a fixed summary bar. On wide windows it sits
/// beside the list ([popOnSuccess] false: it clears itself after sending).
class NewAppointmentForm extends StatefulWidget {
  final int memberId;
  final bool popOnSuccess;
  final VoidCallback? onCreated;

  const NewAppointmentForm({super.key, required this.memberId, this.popOnSuccess = true, this.onCreated});

  @override
  State<NewAppointmentForm> createState() => _NewAppointmentFormState();
}

class _NewAppointmentFormState extends State<NewAppointmentForm> {
  final _notes = TextEditingController();
  final _location = TextEditingController();
  AppointmentCategory? _category;
  AppointmentType _type = AppointmentType.inPerson;
  DateTime? _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<NewAppointmentProvider>().loadCategories());
  }

  @override
  void dispose() {
    _notes.dispose();
    _location.dispose();
    super.dispose();
  }

  void _pickDate(DateTime d) {
    setState(() { _date = d; _time = null; });
    final s = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    context.read<NewAppointmentProvider>().loadSlots(s);
  }

  Future<void> _submit() async {
    final ok = await submitNewAppointment(context,
        memberId: widget.memberId, category: _category, type: _type, date: _date, time: _time,
        location: _location.text, notes: _notes.text, onCreated: widget.onCreated, popOnSuccess: widget.popOnSuccess);
    if (ok && !widget.popOnSuccess && mounted) {
      _notes.clear();
      _location.clear();
      setState(() { _category = null; _date = null; _time = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewAppointmentProvider>();
    if (p.status == NewAppointmentStatus.idle || p.status == NewAppointmentStatus.loadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }
    if (p.categories.isEmpty && p.error != null) {
      return AppointmentCategoriesError(message: p.error!, onRetry: p.loadCategories);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 20, 16, 24), children: [
          AppointmentFormSection(title: context.tr('1. ¿Para qué es la cita?'), child: AppointmentCategoryPicker(
              categories: p.categories, selected: _category, onChanged: (c) => setState(() => _category = c))),
          AppointmentFormSection(title: context.tr('2. ¿Cómo prefieres reunirte?'), child: AppointmentTypePicker(
              type: _type, locationController: _location, onChanged: (t) => setState(() => _type = t))),
          AppointmentFormSection(title: context.tr('3. Día y hora'), child: Column(children: [
            AppointmentDateStrip(selected: _date, onChanged: _pickDate),
            const SizedBox(height: 12),
            AppointmentSlotGrid(date: _date, selected: _time, slots: p.slots,
                loading: p.status == NewAppointmentStatus.loadingSlots, onChanged: (t) => setState(() => _time = t)),
          ])),
          AppointmentFormSection(title: context.tr('4. Cuéntanos en qué podemos ayudarte'), child: TextField(
              controller: _notes, minLines: 3, maxLines: 6,
              decoration: InputDecoration(hintText: context.tr('Escribe una nota para el pastor')))),
          if (p.error != null) AppointmentSubmitErrorBanner(p.error!),
        ]),
      ),
      AppointmentSubmitBar(category: _category, type: _type, date: _date, time: _time,
          submitting: p.status == NewAppointmentStatus.submitting, onSubmit: _submit),
    ]);
  }
}

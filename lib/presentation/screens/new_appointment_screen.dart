import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/appointment.dart';
import '../providers/new_appointment_provider.dart';
import '../widgets/new_appointment/appointment_actions.dart';
import '../widgets/new_appointment/appointment_card.dart';
import '../widgets/new_appointment/appointment_form.dart';
import '../widgets/new_appointment/appointment_pickers.dart';

class NewAppointmentScreen extends StatefulWidget {
  final int memberId;
  final VoidCallback? onCreated;

  const NewAppointmentScreen({
    super.key,
    required this.memberId,
    this.onCreated,
  });

  @override
  State<NewAppointmentScreen> createState() => _NewAppointmentScreenState();
}

class _NewAppointmentScreenState extends State<NewAppointmentScreen> {
  final _notesController = TextEditingController();
  final _locationController = TextEditingController();
  AppointmentCategory? _selectedCategory;
  AppointmentType _selectedType = AppointmentType.inPerson;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<NewAppointmentProvider>().loadCategories(),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewAppointmentProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      body: AppointmentCard(
        provider: provider,
        form: AppointmentForm(
          provider: provider,
          selectedCategory: _selectedCategory,
          selectedType: _selectedType,
          selectedDate: _selectedDate,
          selectedTime: _selectedTime,
          locationController: _locationController,
          notesController: _notesController,
          onCategoryChanged: (v) => setState(() => _selectedCategory = v),
          onTypeChanged: (v) => setState(() => _selectedType = v),
          onPickDate: () async {
            final p = await pickAppointmentDate(context);
            if (p != null && mounted) {
              setState(() {
                _selectedDate = p;
                _selectedTime = null;
              });
            }
          },
          onPickTime: () async {
            final p = await pickAppointmentTime(
              context,
              selectedDate: _selectedDate,
            );
            if (p != null && mounted) setState(() => _selectedTime = p);
          },
          onSubmit: () => submitNewAppointment(
            context,
            memberId: widget.memberId,
            category: _selectedCategory,
            type: _selectedType,
            date: _selectedDate,
            time: _selectedTime,
            location: _locationController.text,
            notes: _notesController.text,
            onCreated: widget.onCreated,
          ),
        ),
      ),
    );
  }
}

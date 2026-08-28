import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/create_appointment_params.dart';
import '../providers/new_appointment_provider.dart';
import '../widgets/gradient_header.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewAppointmentProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      locale: const Locale('es', 'CO'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _selectedTime = null;
    });
    final dateStr =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    if (mounted) {
      context.read<NewAppointmentProvider>().loadSlots(dateStr);
    }
  }

  Future<void> _pickTime() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero selecciona una fecha.')),
      );
      return;
    }
    final slots = context.read<NewAppointmentProvider>().slots;
    await _showTimeSlotPicker(slots);
  }

  Future<void> _showTimeSlotPicker(dynamic slotsResult) async {
    const startHour = 7;
    const endHour = 20;
    final times = <TimeOfDay>[];
    for (var h = startHour; h < endHour; h++) {
      times.add(TimeOfDay(hour: h, minute: 0));
      times.add(TimeOfDay(hour: h, minute: 30));
    }

    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LuminaFaithDesignSystem.radiusXl),
        ),
      ),
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.cardBorderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
              child: Text(
                'Selecciona una hora',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Flexible(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: LuminaFaithDesignSystem.spaceSm,
                  vertical: LuminaFaithDesignSystem.spaceXs,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.2,
                ),
                itemCount: times.length,
                shrinkWrap: true,
                itemBuilder: (ctx, i) {
                  final t = times[i];
                  final slotDt = DateTime(
                    _selectedDate!.year,
                    _selectedDate!.month,
                    _selectedDate!.day,
                    t.hour,
                    t.minute,
                  );
                  final isBooked = slotsResult?.isSlotBooked(slotDt) ?? false;
                  final label = t.format(ctx);
                  return GestureDetector(
                    onTap: isBooked ? null : () => Navigator.pop(ctx, t),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isBooked
                            ? LuminaFaithDesignSystem.surfaceContainerHigh
                            : LuminaFaithDesignSystem.primaryContainer
                                  .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          LuminaFaithDesignSystem.radiusDefault,
                        ),
                        border: Border.all(
                          color: isBooked
                              ? LuminaFaithDesignSystem.cardBorderColor
                              : LuminaFaithDesignSystem.primaryContainer
                                    .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isBooked
                              ? LuminaFaithDesignSystem.secondary
                              : LuminaFaithDesignSystem.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          ],
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      _showError('Selecciona una categoría.');
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      _showError('Selecciona fecha y hora.');
      return;
    }
    if (_selectedType == AppointmentType.inPerson &&
        _locationController.text.trim().isEmpty) {
      _showError('Ingresa la ubicación para la cita presencial.');
      return;
    }
    if (_notesController.text.trim().isEmpty) {
      _showError('Ingresa una nota para la cita.');
      return;
    }

    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final params = CreateAppointmentParams(
      memberId: widget.memberId,
      appointmentCategoryId: _selectedCategory!.id,
      type: _selectedType.apiValue,
      scheduledAt: scheduledAt,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      location: _selectedType == AppointmentType.inPerson
          ? _locationController.text.trim()
          : null,
      meetingLink: null,
    );

    final success = await context.read<NewAppointmentProvider>().submit(params);

    if (!mounted) return;
    if (success) {
      widget.onCreated?.call();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cita creada exitosamente.')),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: LuminaFaithDesignSystem.error,
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    return '${d.day} de ${months[d.month - 1]} de ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<NewAppointmentProvider>();
    final isSubmitting = provider.status == NewAppointmentStatus.submitting;
    final isLoadingCats =
        provider.status == NewAppointmentStatus.loadingCategories;
    final fieldErrors = provider.fieldErrors;

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const GradientHeader(
                title: 'Nueva cita',
                subtitle: 'Completa los datos para agendar tu cita',
                showBackButton: true,
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(
                        LuminaFaithDesignSystem.getCardPadding(context),
                      ),
                      child: isLoadingCats
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 80),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : provider.status == NewAppointmentStatus.error &&
                                provider.categories.isEmpty
                          ? _buildCategoriesError(provider)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel('Categoría'),
                                DropdownButtonFormField<AppointmentCategory>(
                                  initialValue: _selectedCategory,
                                  decoration:
                                      LuminaFaithDesignSystem.fieldDecoration(
                                        hint: 'Selecciona una categoría',
                                      ),
                                  items: provider.categories
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _selectedCategory = v),
                                ),
                                if (fieldErrors['appointment_category_id'] !=
                                    null)
                                  _fieldError(
                                    fieldErrors['appointment_category_id']!
                                        .first,
                                  ),
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceSm,
                                ),
                                _sectionLabel('Tipo de cita'),
                                SegmentedButton<AppointmentType>(
                                  segments: const [
                                    ButtonSegment(
                                      value: AppointmentType.inPerson,
                                      label: Text('Presencial'),
                                      icon: Icon(Icons.location_on_outlined),
                                    ),
                                    ButtonSegment(
                                      value: AppointmentType.virtual,
                                      label: Text('Virtual'),
                                      icon: Icon(Icons.videocam_outlined),
                                    ),
                                  ],
                                  selected: {_selectedType},
                                  onSelectionChanged: (s) =>
                                      setState(() => _selectedType = s.first),
                                ),
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceSm,
                                ),
                                _sectionLabel('Fecha'),
                                _PickerTile(
                                  icon: Icons.calendar_today_outlined,
                                  label: _selectedDate != null
                                      ? _formatDate(_selectedDate!)
                                      : 'Seleccionar fecha',
                                  onTap: _pickDate,
                                  hasValue: _selectedDate != null,
                                ),
                                if (fieldErrors['scheduled_at'] != null)
                                  _fieldError(
                                    fieldErrors['scheduled_at']!.first,
                                  ),
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceXs,
                                ),
                                _sectionLabel('Hora'),
                                _PickerTile(
                                  icon: Icons.access_time_outlined,
                                  label: _selectedTime != null
                                      ? _selectedTime!.format(context)
                                      : 'Seleccionar hora',
                                  onTap: _pickTime,
                                  hasValue: _selectedTime != null,
                                  loadingSlots:
                                      provider.status ==
                                      NewAppointmentStatus.loadingSlots,
                                ),
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceSm,
                                ),
                                if (_selectedType ==
                                    AppointmentType.inPerson) ...[
                                  _sectionLabel('Ubicación'),
                                  TextField(
                                    controller: _locationController,
                                    decoration:
                                        LuminaFaithDesignSystem.fieldDecoration(
                                          hint: 'Ej: Oficina pastoral',
                                          icon: Icons.location_on_outlined,
                                        ),
                                  ),
                                  if (fieldErrors['location'] != null)
                                    _fieldError(fieldErrors['location']!.first),
                                  const SizedBox(
                                    height: LuminaFaithDesignSystem.spaceSm,
                                  ),
                                ],
                                if (_selectedType ==
                                    AppointmentType.virtual) ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      LuminaFaithDesignSystem.spaceMd,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(
                                        LuminaFaithDesignSystem.radiusDefault,
                                      ),
                                      border: Border.all(
                                        color: const Color(0xFFBFDBFE),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDBEAFE),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.videocam_outlined,
                                            color: Color(0xFF2563EB),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(
                                          width:
                                              LuminaFaithDesignSystem.spaceSm,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Enlace de reunión virtual',
                                                style: LuminaFaithDesignSystem
                                                    .bodySm
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: const Color(
                                                        0xFF1E3A8A,
                                                      ),
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Un usuario administrador asignará y compartirá el enlace para tu cita virtual una vez confirmada la solicitud.',
                                                style: LuminaFaithDesignSystem
                                                    .bodySm
                                                    .copyWith(
                                                      color: const Color(
                                                        0xFF2563EB,
                                                      ),
                                                      fontSize: 12.5,
                                                      height: 1.35,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: LuminaFaithDesignSystem.spaceSm,
                                  ),
                                ],
                                _sectionLabel('Notas'),
                                TextField(
                                  controller: _notesController,
                                  maxLines: 3,
                                  decoration:
                                      LuminaFaithDesignSystem.fieldDecoration(
                                        hint:
                                            'Cuéntanos en qué podemos ayudarte...',
                                      ),
                                ),
                                if (fieldErrors['notes'] != null)
                                  _fieldError(fieldErrors['notes']!.first),
                                if (provider.error != null) ...[
                                  const SizedBox(
                                    height: LuminaFaithDesignSystem.spaceXs,
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        size: 16,
                                        color: LuminaFaithDesignSystem.error,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          provider.error!,
                                          style: LuminaFaithDesignSystem.bodySm
                                              .copyWith(
                                                color: LuminaFaithDesignSystem
                                                    .error,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceLg,
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: isSubmitting ? null : _submit,
                                    child: isSubmitting
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('Solicitar cita'),
                                  ),
                                ),
                                const SizedBox(
                                  height: LuminaFaithDesignSystem.spaceLg,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesError(NewAppointmentProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Text(
              provider.error ?? 'Error al cargar categorías.',
              textAlign: TextAlign.center,
              style: LuminaFaithDesignSystem.bodyMd,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            OutlinedButton(
              onPressed: provider.loadCategories,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: LuminaFaithDesignSystem.labelMd.copyWith(
        color: LuminaFaithDesignSystem.secondary,
      ),
    ),
  );

  Widget _fieldError(String msg) => Padding(
    padding: const EdgeInsets.only(top: 4, left: 4),
    child: Text(
      msg,
      style: LuminaFaithDesignSystem.bodySm.copyWith(
        color: LuminaFaithDesignSystem.error,
      ),
    ),
  );
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool hasValue;
  final bool loadingSlots;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.hasValue = false,
    this.loadingSlots = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLow,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: hasValue
                  ? LuminaFaithDesignSystem.primary
                  : LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: hasValue
                      ? LuminaFaithDesignSystem.onBackground
                      : LuminaFaithDesignSystem.secondary,
                ),
              ),
            ),
            if (loadingSlots)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                Icons.chevron_right,
                color: LuminaFaithDesignSystem.secondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

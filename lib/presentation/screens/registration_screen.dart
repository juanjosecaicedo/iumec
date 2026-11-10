import 'package:flutter/material.dart';
import 'package:phonecodes/phonecodes.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/register_member_params.dart';
import '../providers/registration_provider.dart';
import '../widgets/church_selector_field.dart';
import '../widgets/gradient_header.dart';
import '../widgets/skills_input_field.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  int _currentStep = 0;

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _documentNumberCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final _birthDateCtrl = TextEditingController();
  final _membershipDateCtrl = TextEditingController();
  final _decisionDateCtrl = TextEditingController();
  final _baptismDateCtrl = TextEditingController();

  String? _documentType;
  String? _gender;
  String? _maritalStatus;
  String? _selectedChurchId;
  String? _selectedChurchName;
  String _status = 'active';
  final _statusFieldKey = GlobalKey<FormFieldState<String>>();
  List<String> _skills = [];

  DateTime? _birthDate;
  DateTime? _membershipDate;
  DateTime? _decisionDate;
  DateTime? _baptismDate;

  bool _madeDecision = false;
  bool _baptized = false;

  Country _selectedCountry = Country.colombia;

  @override
  void dispose() {
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _documentNumberCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _skillsCtrl,
      _notesCtrl,
      _birthDateCtrl,
      _membershipDateCtrl,
      _decisionDateCtrl,
      _baptismDateCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate(
    DateTime? current,
    TextEditingController ctrl,
    void Function(DateTime) onPicked, {
    DateTime? lastDate,
  }) async {
    final effectiveLastDate = lastDate ?? DateTime(2100);
    final now = DateTime.now();
    final defaultInitial = now.isAfter(effectiveLastDate)
        ? effectiveLastDate
        : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? defaultInitial,
      firstDate: DateTime(1900),
      lastDate: effectiveLastDate,
    );
    if (picked != null) {
      ctrl.text = _fmt(picked);
      onPicked(picked);
    }
  }

  void _showCountryPicker() {
    final searchCtrl = TextEditingController();
    var filtered = Countries.list;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              maxChildSize: 0.92,
              minChildSize: 0.4,
              expand: false,
              builder: (_, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: TextField(
                        controller: searchCtrl,
                        autofocus: true,
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          hint: 'Buscar país...',
                          icon: Icons.search,
                        ),
                        onChanged: (q) {
                          final query = q.toLowerCase();
                          setModalState(() {
                            filtered = Countries.list
                                .where(
                                  (c) =>
                                      c.name.toLowerCase().contains(query) ||
                                      c.dialCode.contains(query) ||
                                      c.code.toLowerCase().contains(query),
                                )
                                .toList();
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final country = filtered[i];
                          final isSelected = country == _selectedCountry;
                          return ListTile(
                            leading: Text(
                              country.flag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(country.name),
                            trailing: Text(
                              country.dialCode,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? LuminaFaithDesignSystem.primaryContainer
                                    : null,
                              ),
                            ),
                            selected: isSelected,
                            onTap: () {
                              setState(() => _selectedCountry = country);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  bool _validateStep(int step) {
    if (step == 0) {
      return _formKey.currentState?.validate() ?? false;
    }
    if (step == 1) {
      final isValid = _formKey.currentState?.validate() ?? false;
      if (!isValid) return false;
      if (_selectedChurchId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona tu iglesia o sede IUMEC.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
      return true;
    }
    return true;
  }

  void _nextStep() {
    if (_validateStep(_currentStep)) {
      if (_currentStep < 2) {
        setState(() => _currentStep++);
      }
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedChurchId == null) {
      setState(() => _currentStep = 1);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona tu iglesia o sede IUMEC.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final params = RegisterMemberParams(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isEmpty
          ? null
          : '${_selectedCountry.dialCode}${_phoneCtrl.text.trim()}',
      documentType: _documentType,
      documentNumber: _documentNumberCtrl.text.trim().isEmpty
          ? null
          : _documentNumberCtrl.text.trim(),
      birthDate: _birthDate != null ? _fmt(_birthDate!) : null,
      gender: _gender,
      maritalStatus: _maritalStatus,
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      churchId: _selectedChurchId != null
          ? int.tryParse(_selectedChurchId!)
          : null,
      membershipDate: _membershipDate != null ? _fmt(_membershipDate!) : null,
      madeDecision: _madeDecision,
      decisionDate: _madeDecision && _decisionDate != null
          ? _fmt(_decisionDate!)
          : null,
      baptized: _baptized,
      baptismDate: _baptized && _baptismDate != null
          ? _fmt(_baptismDate!)
          : null,
      status: _status,
      skills: List.unmodifiable(_skills),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    context.read<RegistrationProvider>().submit(params);
  }

  void _reset() {
    _formKey.currentState?.reset();
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _documentNumberCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _skillsCtrl,
      _notesCtrl,
      _birthDateCtrl,
      _membershipDateCtrl,
      _decisionDateCtrl,
      _baptismDateCtrl,
    ]) {
      c.clear();
    }
    setState(() {
      _currentStep = 0;
      _documentType = null;
      _gender = null;
      _maritalStatus = null;
      _selectedChurchId = null;
      _selectedChurchName = null;
      _birthDate = null;
      _membershipDate = null;
      _decisionDate = null;
      _baptismDate = null;
      _madeDecision = false;
      _baptized = false;
      _status = 'active';
      _skills = [];
    });
    _statusFieldKey.currentState?.didChange('active');
    context.read<RegistrationProvider>().resetStatus();
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<RegistrationProvider>();

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GradientHeader(
              title: 'Únete a la Comunidad',
              subtitle:
                  'Regístrate oficialmente como miembro de IUMEC para recibir '
                  'acompañamiento pastoral, invitaciones a eventos y vincularte a una sede.',
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: provider.status == RegistrationStatus.success
                    ? _buildSuccess(provider)
                    : _buildForm(provider),
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Datos Personales', 'Contacto y Sede', 'Fe y Bautismo'];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paso ${_currentStep + 1} de 3: ${steps[_currentStep]}',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                '${((_currentStep + 1) / 3 * 100).round()}%',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / 3,
              backgroundColor: Colors.black.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(
                LuminaFaithDesignSystem.primaryContainer,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(RegistrationProvider provider) {
    final isWide = MediaQuery.of(context).size.width > 600;
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: const BorderSide(color: LuminaFaithDesignSystem.cardBorderColor),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepIndicator(),

              // STEP 1: Datos Personales
              if (_currentStep == 0)
                KeyedSubtree(
                  key: const ValueKey('step_0_personal'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section('Identificación Básica'),
                      _row(isWide, [
                        TextFormField(
                          key: const ValueKey('field_first_name'),
                          controller: _firstNameCtrl,
                          textCapitalization: TextCapitalization.words,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Requerido'
                              : null,
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
                            label: 'Nombres *',
                            icon: Icons.person_outline,
                          ),
                        ),
                        TextFormField(
                          key: const ValueKey('field_last_name'),
                          controller: _lastNameCtrl,
                          textCapitalization: TextCapitalization.words,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Requerido'
                              : null,
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
                            label: 'Apellidos *',
                            icon: Icons.person_outline,
                          ),
                        ),
                      ]),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      _row(isWide, [
                        DropdownButtonFormField<String>(
                          key: const ValueKey('field_doc_type'),
                          isExpanded: true,
                          initialValue: _documentType,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) => v == null ? 'Requerido' : null,
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
                            label: 'Tipo de documento *',
                            icon: Icons.badge_outlined,
                          ),
                          dropdownColor:
                              LuminaFaithDesignSystem.surfaceContainerLowest,
                          items: const [
                            DropdownMenuItem(
                              value: 'national_id',
                              child: Text('Cédula de ciudadanía'),
                            ),
                            DropdownMenuItem(
                              value: 'identity_card',
                              child: Text('Tarjeta de identidad'),
                            ),
                            DropdownMenuItem(
                              value: 'passport',
                              child: Text('Pasaporte'),
                            ),
                            DropdownMenuItem(
                              value: 'foreign_id',
                              child: Text('Cédula de extranjería'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _documentType = v),
                        ),
                        TextFormField(
                          key: const ValueKey('field_doc_number'),
                          controller: _documentNumberCtrl,
                          keyboardType: _documentType == 'passport'
                              ? TextInputType.text
                              : TextInputType.number,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Requerido'
                              : null,
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
                            label: 'Número de documento *',
                            icon: Icons.numbers_outlined,
                          ),
                        ),
                      ]),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      _row(isWide, [
                        _dateField(
                          'Fecha de nacimiento *',
                          _birthDateCtrl,
                          Icons.cake_outlined,
                          () => _pickDate(
                            _birthDate,
                            _birthDateCtrl,
                            (d) => setState(() => _birthDate = d),
                            lastDate: DateTime.now(),
                          ),
                          key: const ValueKey('field_birth_date'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Requerido'
                              : null,
                        ),
                        DropdownButtonFormField<String>(
                          key: const ValueKey('field_gender'),
                          initialValue: _gender,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) => v == null ? 'Requerido' : null,
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
                            label: 'Género *',
                            icon: Icons.wc_outlined,
                          ),
                          dropdownColor:
                              LuminaFaithDesignSystem.surfaceContainerLowest,
                          items: const [
                            DropdownMenuItem(
                              value: 'male',
                              child: Text('Masculino'),
                            ),
                            DropdownMenuItem(
                              value: 'female',
                              child: Text('Femenino'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _gender = v),
                        ),
                      ]),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('field_marital_status'),
                        initialValue: _maritalStatus,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) =>
                            v == null ? 'Selecciona tu estado civil' : null,
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Estado civil *',
                          icon: Icons.favorite_outline,
                        ),
                        dropdownColor:
                            LuminaFaithDesignSystem.surfaceContainerLowest,
                        items: const [
                          DropdownMenuItem(
                            value: 'single',
                            child: Text('Soltero/a'),
                          ),
                          DropdownMenuItem(
                            value: 'married',
                            child: Text('Casado/a'),
                          ),
                          DropdownMenuItem(
                            value: 'divorced',
                            child: Text('Divorciado/a'),
                          ),
                          DropdownMenuItem(
                            value: 'widowed',
                            child: Text('Viudo/a'),
                          ),
                          DropdownMenuItem(
                            value: 'free_union',
                            child: Text('Unión libre'),
                          ),
                          DropdownMenuItem(
                            value: 'separated',
                            child: Text('Separado/a'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _maritalStatus = v),
                      ),
                    ],
                  ),
                ),

              // STEP 2: Contacto e Información de Sede
              if (_currentStep == 1)
                KeyedSubtree(
                  key: const ValueKey('step_1_contact'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section('Información de Contacto'),
                      TextFormField(
                        key: const ValueKey('field_email'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'El correo es requerido';
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(v.trim())) {
                            return 'Correo inválido';
                          }
                          return null;
                        },
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Correo electrónico *',
                          icon: Icons.mail_outline,
                        ),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      TextFormField(
                        key: const ValueKey('field_phone'),
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'El teléfono es requerido';
                          }
                          final digits = v.replaceAll(RegExp(r'\D'), '');
                          if (digits.length < 7) {
                            return 'Teléfono inválido';
                          }
                          return null;
                        },
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Teléfono / WhatsApp *',
                          hint: '300 000 0000',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          prefix: GestureDetector(
                            onTap: _showCountryPicker,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${_selectedCountry.flag}  ${_selectedCountry.dialCode}',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  const Icon(Icons.arrow_drop_down, size: 18),
                                  const SizedBox(width: 4),
                                  const Text('|'),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      TextFormField(
                        key: const ValueKey('field_address'),
                        controller: _addressCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Dirección de residencia',
                          icon: Icons.location_on_outlined,
                        ),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                      _section('Sede IUMEC'),
                      ChurchSelectorField(
                        key: const ValueKey('field_church'),
                        initialValue: _selectedChurchId,
                        initialName: _selectedChurchName,
                        validator: (v) =>
                            v == null ? 'Selecciona tu iglesia' : null,
                        onChanged: (v) => setState(() => _selectedChurchId = v),
                        onNameChanged: (name) =>
                            setState(() => _selectedChurchName = name),
                      ),
                    ],
                  ),
                ),

              // STEP 3: Trayectoria Eclesial & Notas
              if (_currentStep == 2)
                KeyedSubtree(
                  key: const ValueKey('step_2_faith'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section('Trayectoria de Fe'),
                      _dateField(
                        'Fecha de ingreso a la congregación',
                        _membershipDateCtrl,
                        Icons.calendar_today_outlined,
                        () => _pickDate(
                          _membershipDate,
                          _membershipDateCtrl,
                          (d) => setState(() => _membershipDate = d),
                        ),
                        key: const ValueKey('field_membership_date'),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      DropdownButtonFormField<String>(
                        key: _statusFieldKey,
                        isExpanded: true,
                        initialValue: _status,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Requerido' : null,
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Estado del miembro *',
                          icon: Icons.verified_user_outlined,
                        ),
                        dropdownColor:
                            LuminaFaithDesignSystem.surfaceContainerLowest,
                        items: const [
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Activo'),
                          ),
                          DropdownMenuItem(
                            value: 'inactive',
                            child: Text('Inactivo'),
                          ),
                          DropdownMenuItem(
                            value: 'transferred',
                            child: Text('Trasladado'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _status = v);
                          }
                        },
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      Material(
                        color: LuminaFaithDesignSystem.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          LuminaFaithDesignSystem.radiusMd,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: _madeDecision,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: LuminaFaithDesignSystem.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusMd,
                            ),
                          ),
                          title: Text(
                            'He tomado profesión de fe / decisión por Cristo',
                            style: LuminaFaithDesignSystem.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _madeDecision = v ?? false;
                            if (!_madeDecision) {
                              _decisionDate = null;
                              _decisionDateCtrl.clear();
                            }
                          }),
                        ),
                      ),
                      if (_madeDecision) ...[
                        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                        _dateField(
                          'Fecha de la decisión',
                          _decisionDateCtrl,
                          Icons.event_available_outlined,
                          () => _pickDate(
                            _decisionDate,
                            _decisionDateCtrl,
                            (d) => setState(() => _decisionDate = d),
                          ),
                          key: const ValueKey('field_decision_date'),
                        ),
                      ],
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      Material(
                        color: LuminaFaithDesignSystem.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          LuminaFaithDesignSystem.radiusMd,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: _baptized,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: LuminaFaithDesignSystem.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusMd,
                            ),
                          ),
                          title: Text(
                            'He sido bautizado/a en agua',
                            style: LuminaFaithDesignSystem.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _baptized = v ?? false;
                            if (!_baptized) {
                              _baptismDate = null;
                              _baptismDateCtrl.clear();
                            }
                          }),
                        ),
                      ),
                      if (_baptized) ...[
                        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                        _dateField(
                          'Fecha de bautismo',
                          _baptismDateCtrl,
                          Icons.water_outlined,
                          () => _pickDate(
                            _baptismDate,
                            _baptismDateCtrl,
                            (d) => setState(() => _baptismDate = d),
                          ),
                          key: const ValueKey('field_baptism_date'),
                        ),
                      ],
                      const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                      _section('Habilidades y Dones (Opcional)'),
                      SkillsInputField(
                        key: const ValueKey('field_skills'),
                        controller: _skillsCtrl,
                        skills: _skills,
                        onChanged: (updated) =>
                            setState(() => _skills = updated),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                      _section('Notas o Peticiones (Opcional)'),
                      TextFormField(
                        key: const ValueKey('field_notes'),
                        controller: _notesCtrl,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Notas adicionales',
                          hint: 'Petición especial o información adicional...',
                          icon: Icons.notes_outlined,
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),

              if (provider.status == RegistrationStatus.error) ...[
                Container(
                  padding: const EdgeInsets.all(
                    LuminaFaithDesignSystem.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: LuminaFaithDesignSystem.errorContainer,
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusDefault,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: LuminaFaithDesignSystem.error,
                      ),
                      const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
                      Expanded(
                        child: Text(
                          provider.errorMessage ?? 'Error desconocido',
                          style: LuminaFaithDesignSystem.bodySm.copyWith(
                            color: LuminaFaithDesignSystem.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              ],

              // Navigation Stepper Buttons
              Row(
                children: [
                  if (_currentStep > 0) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusMd,
                          ),
                        ),
                      ),
                      onPressed: provider.status == RegistrationStatus.loading
                          ? null
                          : _prevStep,
                      child: const Text('Atrás'),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            LuminaFaithDesignSystem.primaryContainer,
                        foregroundColor: const Color(0xFF082100),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusMd,
                          ),
                        ),
                        elevation: 1,
                      ),
                      onPressed: provider.status == RegistrationStatus.loading
                          ? null
                          : (_currentStep < 2 ? _nextStep : _submit),
                      child: provider.status == RegistrationStatus.loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF082100),
                              ),
                            )
                          : Text(
                              _currentStep < 2
                                  ? 'Siguiente paso'
                                  : 'Completar Registro',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String label) => Padding(
    padding: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceXs),
    child: Text(
      label,
      style: LuminaFaithDesignSystem.labelMd.copyWith(
        color: LuminaFaithDesignSystem.primary,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _row(bool isWide, List<Widget> children) {
    if (isWide) {
      final items = <Widget>[];
      for (int i = 0; i < children.length; i++) {
        items.add(Expanded(child: children[i]));
        if (i < children.length - 1) items.add(const SizedBox(width: 8));
      }
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: items);
    }
    return Column(
      children: children
          .map(
            (c) => Padding(padding: const EdgeInsets.only(bottom: 8), child: c),
          )
          .toList(),
    );
  }

  Widget _dateField(
    String label,
    TextEditingController ctrl,
    IconData icon,
    VoidCallback onTap, {
    Key? key,
    FormFieldValidator<String>? validator,
  }) => TextFormField(
    key: key,
    controller: ctrl,
    readOnly: true,
    onTap: onTap,
    autovalidateMode: validator != null
        ? AutovalidateMode.onUserInteraction
        : null,
    validator: validator,
    decoration: LuminaFaithDesignSystem.fieldDecoration(
      label: label,
      icon: icon,
      suffixIcon: const Icon(Icons.calendar_month_outlined),
    ),
  );

  Widget _buildSuccess(RegistrationProvider provider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: LuminaFaithDesignSystem.primaryContainer,
              size: 72,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              '¡Registro Exitoso!',
              style: LuminaFaithDesignSystem.headlineMd.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              'Gracias, ${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}. '
              'Tus datos han sido registrados en el sistema de la congregación IUMEC. '
              'Te hemos enviado una confirmación a ${_emailCtrl.text.trim()}.',
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuminaFaithDesignSystem.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusDefault,
                  ),
                ),
              ),
              onPressed: _reset,
              child: const Text('Registrar a otra persona'),
            ),
          ],
        ),
      ),
    );
  }
}

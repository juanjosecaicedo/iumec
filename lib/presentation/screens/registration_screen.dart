import 'package:flutter/material.dart';
import 'package:phonecodes/phonecodes.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/register_member_params.dart';
import '../providers/registration_provider.dart';
import '../widgets/church_selector_field.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _documentNumberCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final _birthDateCtrl = TextEditingController();
  final _membershipDateCtrl = TextEditingController();
  final _decisionDateCtrl = TextEditingController();
  final _baptismDateCtrl = TextEditingController();

  String? _documentType;
  String? _gender;
  String? _maritalStatus;
  String? _selectedChurchId;

  DateTime? _birthDate;
  DateTime? _membershipDate;
  DateTime? _decisionDate;
  DateTime? _baptismDate;

  bool _madeDecision = false;
  bool _baptized = false;

  Country _selectedCountry = Country.colombia;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _documentNumberCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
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
    void Function(DateTime) onPicked,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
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
      _notesCtrl,
      _birthDateCtrl,
      _membershipDateCtrl,
      _decisionDateCtrl,
      _baptismDateCtrl,
    ]) {
      c.clear();
    }
    setState(() {
      _documentType = null;
      _gender = null;
      _maritalStatus = null;
      _selectedChurchId = null;
      _birthDate = null;
      _membershipDate = null;
      _decisionDate = null;
      _baptismDate = null;
      _madeDecision = false;
      _baptized = false;
    });
    context.read<RegistrationProvider>().resetStatus();
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<RegistrationProvider>();

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: margin,
            vertical: LuminaFaithDesignSystem.spaceLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Registro',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                'Únete a la Comunidad',
                style: LuminaFaithDesignSystem.headlineLg,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'Conéctate de manera activa. Regístrate para recibir devocionales, invitaciones a eventos y noticias de nuestras iglesias y misiones.',
                style: LuminaFaithDesignSystem.bodyLg,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
              if (provider.status == RegistrationStatus.success)
                _buildSuccess(provider)
              else
                _buildForm(provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(RegistrationProvider provider) {
    final isWide = MediaQuery.of(context).size.width > 600;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Formulario de Registro',
                style: LuminaFaithDesignSystem.headlineSm,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),

              // Datos Personales
              _section('Datos Personales'),
              _row(isWide, [
                TextFormField(
                  controller: _firstNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  decoration: LuminaFaithDesignSystem.fieldDecoration(
                    label: 'Nombres *',
                    icon: Icons.person_outline,
                  ),
                ),
                TextFormField(
                  controller: _lastNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  decoration: LuminaFaithDesignSystem.fieldDecoration(
                    label: 'Apellidos *',
                    icon: Icons.person_outline,
                  ),
                ),
              ]),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              _row(isWide, [
                DropdownButtonFormField<String>(
                  initialValue: _documentType,
                  decoration: LuminaFaithDesignSystem.fieldDecoration(
                    label: 'Tipo de documento',
                    icon: Icons.badge_outlined,
                  ),
                  dropdownColor: LuminaFaithDesignSystem.surfaceContainerLowest,
                  items: const [
                    DropdownMenuItem(
                      value: 'national_id',
                      child: Text('Cédula de ciudadanía'),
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
                  controller: _documentNumberCtrl,
                  keyboardType: TextInputType.number,
                  decoration: LuminaFaithDesignSystem.fieldDecoration(
                    label: 'Número de documento',
                    icon: Icons.numbers_outlined,
                  ),
                ),
              ]),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              _row(isWide, [
                _dateField(
                  'Fecha de nacimiento',
                  _birthDateCtrl,
                  Icons.cake_outlined,
                  () => _pickDate(
                    _birthDate,
                    _birthDateCtrl,
                    (d) => setState(() => _birthDate = d),
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: LuminaFaithDesignSystem.fieldDecoration(
                    label: 'Género',
                    icon: Icons.wc_outlined,
                  ),
                  dropdownColor: LuminaFaithDesignSystem.surfaceContainerLowest,
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Masculino')),
                    DropdownMenuItem(value: 'female', child: Text('Femenino')),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                ),
              ]),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              DropdownButtonFormField<String>(
                initialValue: _maritalStatus,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  label: 'Estado civil',
                  icon: Icons.favorite_outline,
                ),
                dropdownColor: LuminaFaithDesignSystem.surfaceContainerLowest,
                items: const [
                  DropdownMenuItem(value: 'single', child: Text('Soltero/a')),
                  DropdownMenuItem(value: 'married', child: Text('Casado/a')),
                  DropdownMenuItem(
                    value: 'divorced',
                    child: Text('Divorciado/a'),
                  ),
                  DropdownMenuItem(value: 'widowed', child: Text('Viudo/a')),
                  DropdownMenuItem(
                    value: 'separated',
                    child: Text('Separado/a'),
                  ),
                ],
                onChanged: (v) => setState(() => _maritalStatus = v),
              ),

              // Contacto
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              _section('Información de Contacto'),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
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
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  label: 'Teléfono',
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
                controller: _addressCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  label: 'Dirección',
                  icon: Icons.location_on_outlined,
                ),
              ),

              // Iglesia
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              _section('Información de la Iglesia'),
              ChurchSelectorField(
                initialValue: _selectedChurchId,
                validator: (v) => v == null ? 'Selecciona tu iglesia' : null,
                onChanged: (v) => setState(() => _selectedChurchId = v),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              _dateField(
                'Fecha de membresía',
                _membershipDateCtrl,
                Icons.calendar_today_outlined,
                () => _pickDate(
                  _membershipDate,
                  _membershipDateCtrl,
                  (d) => setState(() => _membershipDate = d),
                ),
              ),
              CheckboxListTile(
                value: _madeDecision,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: LuminaFaithDesignSystem.primaryContainer,
                title: Text(
                  'Ha tomado una decisión de fe',
                  style: LuminaFaithDesignSystem.bodyMd,
                ),
                onChanged: (v) => setState(() {
                  _madeDecision = v ?? false;
                  if (!_madeDecision) {
                    _decisionDate = null;
                    _decisionDateCtrl.clear();
                  }
                }),
              ),
              if (_madeDecision) ...[
                _dateField(
                  'Fecha de la decisión',
                  _decisionDateCtrl,
                  Icons.event_available_outlined,
                  () => _pickDate(
                    _decisionDate,
                    _decisionDateCtrl,
                    (d) => setState(() => _decisionDate = d),
                  ),
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              ],
              CheckboxListTile(
                value: _baptized,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: LuminaFaithDesignSystem.primaryContainer,
                title: Text(
                  'Ha sido bautizado/a',
                  style: LuminaFaithDesignSystem.bodyMd,
                ),
                onChanged: (v) => setState(() {
                  _baptized = v ?? false;
                  if (!_baptized) {
                    _baptismDate = null;
                    _baptismDateCtrl.clear();
                  }
                }),
              ),
              if (_baptized) ...[
                _dateField(
                  'Fecha de bautismo',
                  _baptismDateCtrl,
                  Icons.water_outlined,
                  () => _pickDate(
                    _baptismDate,
                    _baptismDateCtrl,
                    (d) => setState(() => _baptismDate = d),
                  ),
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              ],

              // Notas
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              _section('Notas Adicionales'),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  label: 'Notas',
                  hint: 'Información adicional...',
                  icon: Icons.notes_outlined,
                  alignLabelWithHint: true,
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

              ElevatedButton(
                onPressed: provider.status == RegistrationStatus.loading
                    ? null
                    : _submit,
                child: provider.status == RegistrationStatus.loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Enviar Registro'),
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
    VoidCallback onTap,
  ) => TextFormField(
    controller: ctrl,
    readOnly: true,
    onTap: onTap,
    decoration: LuminaFaithDesignSystem.fieldDecoration(
      label: label,
      icon: icon,
      suffixIcon: const Icon(Icons.calendar_month_outlined),
    ),
  );

  Widget _buildSuccess(RegistrationProvider provider) {
    return Card(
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
              'Hemos registrado tus datos con éxito. '
              'Pronto recibirás noticias en ${_emailCtrl.text.trim()}.',
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            OutlinedButton(
              onPressed: _reset,
              child: const Text('Registrar otra persona'),
            ),
          ],
        ),
      ),
    );
  }
}

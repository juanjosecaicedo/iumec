import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/new_kid.dart';
import 'kid_birth_date_field.dart';

class KidFormControllers {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final allergies = TextEditingController();
  final notes = TextEditingController();
  final birthDate = ValueNotifier<DateTime?>(null);

  String? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  NewKid toKid() => NewKid(
        firstName: firstName.text.trim(),
        lastName: lastName.text.trim(),
        birthDate: birthDate.value!,
        allergies: _opt(allergies),
        medicalNotes: _opt(notes),
      );

  void dispose() {
    for (final c in [firstName, lastName, allergies, notes]) {
      c.dispose();
    }
    birthDate.dispose();
  }
}

class KidFormFields extends StatelessWidget {
  final KidFormControllers controllers;
  const KidFormFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    String? required(String? v) => (v ?? '').trim().isEmpty ? context.tr('Este campo es obligatorio') : null;
    return Column(children: [
      TextFormField(
        controller: controllers.firstName,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: context.tr('Nombres')),
        validator: required,
      ),
      TextFormField(
        controller: controllers.lastName,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: context.tr('Apellidos')),
        validator: required,
      ),
      KidBirthDateField(value: controllers.birthDate),
      const SizedBox(height: 16),
      TextFormField(
        controller: controllers.allergies,
        maxLength: 255,
        decoration: InputDecoration(labelText: context.tr('Alergias'), hintText: context.tr('Ej.: maní, lactosa')),
      ),
      TextFormField(
        controller: controllers.notes,
        maxLines: 3,
        maxLength: 1000,
        decoration: InputDecoration(labelText: context.tr('Notas médicas o de cuidado')),
      ),
    ]);
  }
}

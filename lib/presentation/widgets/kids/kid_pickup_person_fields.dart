import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';

class KidPickupPersonControllers {
  final name = TextEditingController();
  final relationship = TextEditingController();
  final document = TextEditingController();

  NewKidPickupPerson toPerson(String photoPath) => NewKidPickupPerson(
        name: name.text.trim(),
        relationship: relationship.text.trim().isEmpty ? null : relationship.text.trim(),
        documentLast4: document.text.trim().isEmpty ? null : document.text.trim(),
        photoPath: photoPath,
      );

  void dispose() {
    name.dispose();
    relationship.dispose();
    document.dispose();
  }
}

class KidPickupPersonFields extends StatelessWidget {
  final KidPickupPersonControllers controllers;
  const KidPickupPersonFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TextFormField(
        controller: controllers.name,
        maxLength: 150,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: context.tr('Nombre completo')),
        validator: (v) => (v ?? '').trim().isEmpty ? context.tr('Escribe el nombre') : null,
      ),
      TextFormField(
        controller: controllers.relationship,
        maxLength: 50,
        decoration: InputDecoration(labelText: context.tr('Parentesco'), hintText: context.tr('Ej.: abuela, tío')),
      ),
      TextFormField(
        controller: controllers.document,
        maxLength: 4,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: context.tr('Últimos 4 dígitos del documento')),
        validator: (v) {
          final value = (v ?? '').trim();
          return value.isEmpty || RegExp(r'^\d{4}$').hasMatch(value) ? null : context.tr('Escribe 4 dígitos');
        },
      ),
    ]);
  }
}

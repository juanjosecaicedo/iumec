import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Where to send the order, and the number to call on arrival.
class ShippingFields extends StatelessWidget {
  final TextEditingController address;
  final TextEditingController phone;
  final TextEditingController notes;

  const ShippingFields({super.key, required this.address, required this.phone, required this.notes});

  @override
  Widget build(BuildContext context) {
    String? required(String? value) => (value ?? '').trim().isEmpty ? context.tr('Este campo es obligatorio') : null;

    return Column(spacing: 14, children: [
      TextFormField(
        controller: address,
        validator: required,
        maxLength: 255,
        textCapitalization: TextCapitalization.sentences,
        autofillHints: const [AutofillHints.fullStreetAddress],
        decoration: InputDecoration(labelText: context.tr('Dirección'), counterText: ''),
      ),
      TextFormField(
        controller: phone,
        validator: required,
        maxLength: 30,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        decoration: InputDecoration(labelText: context.tr('Teléfono'), counterText: ''),
      ),
      TextFormField(
        controller: notes,
        maxLength: 300,
        minLines: 1,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: context.tr('Indicaciones para llegar (opcional)'), counterText: ''),
      ),
    ]);
  }
}

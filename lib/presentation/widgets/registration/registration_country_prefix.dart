import 'package:material_ui/material_ui.dart';
import 'package:phonecodes/phonecodes.dart';

class RegistrationCountryPrefix extends StatelessWidget {
  final Country selectedCountry;
  final VoidCallback onTap;

  const RegistrationCountryPrefix({
    super.key,
    required this.selectedCountry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${selectedCountry.flag}  ${selectedCountry.dialCode}',
              style: const TextStyle(fontSize: 15),
            ),
            const Icon(Icons.arrow_drop_down, size: 18),
            const SizedBox(width: 4),
            const Text('|'),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

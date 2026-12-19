import 'package:material_ui/material_ui.dart';

class PrayerSectionTitle extends StatelessWidget {
  final String text;
  const PrayerSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );
}

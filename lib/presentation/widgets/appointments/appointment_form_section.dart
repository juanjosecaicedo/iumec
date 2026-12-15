import 'package:material_ui/material_ui.dart';

/// A numbered step of the booking form.
class AppointmentFormSection extends StatelessWidget {
  final String title;
  final Widget child;

  const AppointmentFormSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
          title,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
        ),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class AppointmentInfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const AppointmentInfoSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            ...children,
          ],
        ),
      ),
    );
  }
}

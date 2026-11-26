import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class OtpHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const OtpHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, size: 28, color: cs.onSurface),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceMd),
        Text(
          title,
          style: theme.textTheme.headlineLarge!.copyWith(
            fontSize: 28,
            height: 36 / 28,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall!.copyWith(fontSize: 15, height: 1.5),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class RegistrationErrorBanner extends StatelessWidget {
  final String message;

  const RegistrationErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceXs),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(
          LuminaFaithDesignSystem.radiusDefault,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

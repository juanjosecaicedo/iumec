import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
class PendingAttendanceErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const PendingAttendanceErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!,
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          OutlinedButton(onPressed: onRetry, child: Text(context.tr('Reintentar'))),
        ],
      ),
    );
  }
}

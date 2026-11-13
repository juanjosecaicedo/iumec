import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class DocumentLookupErrorBanner extends StatelessWidget {
  final String error;
  const DocumentLookupErrorBanner({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            size: 16,
            color: LuminaFaithDesignSystem.error,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: LuminaFaithDesignSystem.onErrorContainer,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

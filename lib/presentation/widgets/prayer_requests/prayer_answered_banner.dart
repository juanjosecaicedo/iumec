import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class PrayerAnsweredBanner extends StatelessWidget {
  final String note;
  const PrayerAnsweredBanner({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.activeFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: LuminaFaithDesignSystem.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 15,
              ),
              const SizedBox(width: 6),
              Text(
                context.tr('Nota de gratitud'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: const TextStyle(fontSize: 12.5, color: LuminaFaithDesignSystem.textPrimary),
          ),
        ],
      ),
    );
  }
}

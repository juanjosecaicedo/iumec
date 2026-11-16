import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class PrayerPrayButton extends StatelessWidget {
  final bool hasPrayed;
  final int count;
  final bool loading;
  final VoidCallback onPressed;

  const PrayerPrayButton({
    super.key,
    required this.hasPrayed,
    required this.count,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeColor = LuminaFaithDesignSystem.primary;

    return OutlinedButton.icon(
      onPressed: loading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: hasPrayed ? Colors.white : activeColor,
        backgroundColor: hasPrayed ? activeColor : Colors.transparent,
        side: BorderSide(
          color: hasPrayed ? activeColor : cs.outlineVariant,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: const Size(0, 34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      icon: loading
          ? SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: hasPrayed ? Colors.white : activeColor,
              ),
            )
          : Icon(
              hasPrayed ? Icons.favorite : Icons.favorite_border,
              size: 16,
            ),
      label: Text(
        '${hasPrayed ? context.tr('Orando') : context.tr('Estoy orando')} ($count)',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

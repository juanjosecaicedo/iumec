import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';

class PrayerStatusBadge extends StatelessWidget {
  final PrayerRequest request;
  const PrayerStatusBadge({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final (lightBg, lightFg, label) = switch (request.status) {
      'answered' => (
          LuminaFaithDesignSystem.activeFill,
          LuminaFaithDesignSystem.primary,
          context.tr('Respondida'),
        ),
      'archived' => (
          LuminaFaithDesignSystem.surfaceMuted,
          LuminaFaithDesignSystem.textSecondary,
          context.tr('Archivada'),
        ),
      _ => (
          LuminaFaithDesignSystem.surfaceMuted,
          LuminaFaithDesignSystem.textPrimary,
          context.tr('Activa'),
        ),
    };
    final bg = LuminaFaithDesignSystem.adaptiveTintedBg(
      context,
      lightFg,
      lightBg: lightBg,
    );
    final fg = LuminaFaithDesignSystem.adaptiveAccent(context, lightFg);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

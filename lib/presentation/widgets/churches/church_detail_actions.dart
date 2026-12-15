import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import 'church_share.dart';

/// The church's main actions as three tiles: directions (the main one),
/// email (when it has one) and share.
class ChurchDetailActions extends StatelessWidget {
  final Church church;
  const ChurchDetailActions({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final email = church.email?.trim();
    final hasEmail = email != null && email.isNotEmpty;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg - 2),
    );
    const padding = EdgeInsets.symmetric(vertical: 14);

    Widget tile(IconData icon, String label) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        );

    return Row(
      children: [
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(shape: shape, padding: padding),
            onPressed: () => openChurchDirections(church),
            child: tile(Icons.near_me_outlined, context.tr('Cómo llegar')),
          ),
        ),
        if (hasEmail) ...[
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(shape: shape, padding: padding),
              onPressed: () => ChurchShare.email(email!),
              child: tile(Icons.mail_outline, context.tr('Correo')),
            ),
          ),
        ],
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(shape: shape, padding: padding),
            onPressed: () => ChurchShare.share(context, church),
            child: tile(Icons.ios_share, context.tr('Compartir')),
          ),
        ),
      ],
    );
  }
}

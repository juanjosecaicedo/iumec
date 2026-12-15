import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church_directory_entry.dart';
import 'church_share.dart';

/// "Cómo llegar" plus email and share buttons, for the nearest church card.
class ChurchNearestCardActions extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  final Color iconColor;

  const ChurchNearestCardActions({
    super.key,
    required this.entry,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final church = entry.church;
    final email = church.email;
    final side = BorderSide(color: iconColor.withValues(alpha: 0.3));

    Widget square(IconData icon, String tooltip, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton.outlined(
            tooltip: tooltip,
            onPressed: onTap,
            style: IconButton.styleFrom(
              side: side,
              minimumSize: const Size(48, 48),
            ),
            icon: Icon(icon, size: 20, color: iconColor),
          ),
        );

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => openChurchDirections(church),
            icon: const Icon(Icons.near_me_outlined, size: 18),
            label: Text(context.tr('Cómo llegar')),
          ),
        ),
        if (email != null && email.trim().isNotEmpty)
          square(Icons.mail_outline, context.tr('Enviar correo'), () => ChurchShare.email(email)),
        square(Icons.ios_share, context.tr('Compartir sede'), () => ChurchShare.share(context, church)),
      ],
    );
  }
}

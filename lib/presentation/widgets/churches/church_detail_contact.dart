import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/church.dart';
import 'church_share.dart';

/// The church's email (with copy) and its website and social pages.
/// Hidden when the church has none.
class ChurchDetailContact extends StatelessWidget {
  final Church church;
  const ChurchDetailContact({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final email = church.email?.trim();
    final links = church.socialLinks;
    final rows = <Widget>[
      if (email != null && email.isNotEmpty)
        _row(context, Icons.mail_outline, context.tr('Correo'), email,
            onTap: () => ChurchShare.email(email),
            trailing: IconButton(
              tooltip: context.tr('Copiar correo'),
              icon: const Icon(Icons.copy_outlined, size: 18),
              onPressed: () => ChurchShare.copy(context, email),
            )),
      if (links.websiteUrl != null)
        _row(context, Icons.language, context.tr('Sitio web'), links.websiteUrl!,
            onTap: () => openExternalUrl(links.websiteUrl)),
      if (links.facebookUrl != null)
        _row(context, Icons.facebook, 'Facebook', links.facebookUrl!,
            onTap: () => openExternalUrl(links.facebookUrl)),
      if (links.instagramUrl != null)
        _row(context, Icons.camera_alt_outlined, 'Instagram', links.instagramUrl!,
            onTap: () => openExternalUrl(links.instagramUrl)),
      if (links.youtubeUrl != null)
        _row(context, Icons.play_circle_outline, 'YouTube', links.youtubeUrl!,
            onTap: () => openExternalUrl(links.youtubeUrl)),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Contacto'),
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        ...rows,
      ],
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value,
      {required VoidCallback onTap, Widget? trailing}) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: cs.surfaceContainer,
        child: Icon(icon, size: 20, color: cs.onSurface),
      ),
      title: Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      subtitle: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface),
      ),
      trailing: trailing,
    );
  }
}

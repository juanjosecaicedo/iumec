import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'member_avatar_view.dart';

/// How the member will look with what they picked.
class AvatarPickerPreview extends StatelessWidget {
  final String name;
  final String? url;
  final Uint8List? photo;
  final String? color;

  const AvatarPickerPreview({super.key, required this.name, this.url, this.photo, this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bytes = photo;
    return Row(
      children: [
        bytes != null
            ? ClipOval(child: Image.memory(bytes, width: 72, height: 72, fit: BoxFit.cover))
            : MemberAvatarView(name: name, url: url, color: color, size: 72),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('Vista previa'), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                context.tr('Así te verán en la app y en el panel de tu iglesia.'),
                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';
import 'avatar_picker_sheet.dart';
import 'member_avatar_view.dart';

/// The member's big avatar in "Mi perfil", with the camera button and the
/// link that open "Cambiar avatar".
class MemberAvatarEditButton extends StatelessWidget {
  final MemberFullProfile profile;
  final String name;

  const MemberAvatarEditButton({super.key, required this.profile, required this.name});

  void _open(BuildContext context) => showAvatarPickerSheet(
        context,
        memberId: profile.id,
        name: name,
        current: profile.avatar,
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox.square(
          dimension: 112,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: MemberAvatarView(name: name, url: profile.avatar.url, color: profile.avatar.color, size: 104),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Tooltip(
                  message: context.tr('Cambiar avatar'),
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: cs.onSurface,
                      foregroundColor: cs.surface,
                      minimumSize: const Size.square(44),
                      side: BorderSide(color: cs.surface, width: 3),
                    ),
                    onPressed: () => _open(context),
                    icon: const Icon(Icons.photo_camera_outlined, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => _open(context),
          child: Text(context.tr('Cambiar foto o avatar')),
        ),
      ],
    );
  }
}

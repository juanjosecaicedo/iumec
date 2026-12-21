import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/member_avatar.dart';
import 'member_avatar_view.dart';

/// One avatar of the pack; ringed and checked when chosen.
class AvatarPresetTile extends StatelessWidget {
  final AvatarPreset preset;
  final bool selected;
  final VoidCallback onTap;

  const AvatarPresetTile({super.key, required this.preset, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: preset.label,
      child: InkWell(
        customBorder: const CircleBorder(),
        mouseCursor: SystemMouseCursors.click,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? cs.primary : Colors.transparent, width: 2),
              ),
              child: LayoutBuilder(
                builder: (_, c) => MemberAvatarView(name: preset.label, url: preset.url, size: c.maxWidth),
              ),
            ),
            if (selected)
              Positioned(
                right: -2,
                bottom: -2,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: cs.primary,
                  child: Icon(Icons.check, size: 13, color: cs.onPrimary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

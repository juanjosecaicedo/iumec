import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import 'member_avatar_view.dart';

/// "INICIALES": the member's initials in each color they can pick.
class AvatarInitialsRow extends StatelessWidget {
  final String name;
  final String? selected;
  final ValueChanged<String> onSelected;

  const AvatarInitialsRow({super.key, required this.name, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        );
    return LayoutBuilder(
      builder: (context, c) {
        final columns = (c.maxWidth / 68).floor().clamp(4, 8);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Iniciales').toUpperCase(), style: label),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final hex in MemberAvatar.initialsColors)
                  Semantics(
                    selected: hex == selected,
                    button: true,
                    label: context.tr('Iniciales'),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      mouseCursor: SystemMouseCursors.click,
                      onTap: () => onSelected(hex),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: hex == selected ? cs.primary : Colors.transparent, width: 2),
                        ),
                        child: LayoutBuilder(
                          builder: (_, box) => MemberAvatarView(
                            name: name,
                            size: box.maxWidth,
                            color: hex == MemberAvatar.neutralColor ? null : hex,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

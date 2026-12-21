import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'member_avatar/member_avatar_view.dart';

class NavigationMemberMenuChip extends StatelessWidget {
  final String initials;
  final String firstName;
  final String fullName;
  final String? avatarUrl;
  final String? avatarColor;

  const NavigationMemberMenuChip({
    super.key,
    required this.initials,
    required this.firstName,
    required this.fullName,
    this.avatarUrl,
    this.avatarColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MemberAvatarView(
            name: fullName.isNotEmpty ? fullName : initials,
            url: avatarUrl,
            color: avatarColor,
            size: 24,
            background: cs.primaryContainer,
            foreground: cs.primary,
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 84),
            child: Text(
              firstName,
              style: tt.bodySmall!.copyWith(color: cs.onSurface, fontWeight: FontWeight.bold, fontSize: 12),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 4),
          Icon(LucideIcons.chevronDown, size: 14, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}

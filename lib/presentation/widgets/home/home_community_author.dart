import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../cheer/cheer_button.dart';
import '../member_avatar/member_avatar_view.dart';

/// Who wrote it, how many joined in, and the button to join.
class HomeCommunityAuthor extends StatelessWidget {
  /// Null when they chose not to say it.
  final String? name;
  final String detail;
  final String emoji;
  final String actionLabel;
  final bool isActive;
  final Color background;
  final Color foreground;
  final Color avatarColor;

  /// Null while it is being saved.
  final VoidCallback? onAction;

  const HomeCommunityAuthor({
    super.key,
    required this.name,
    required this.detail,
    required this.emoji,
    required this.actionLabel,
    required this.isActive,
    required this.background,
    required this.foreground,
    required this.avatarColor,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shownName = name ?? context.tr('Anónimo');
    Text line(String text, TextStyle style, {int lines = 1}) =>
        Text(text, maxLines: lines, overflow: TextOverflow.ellipsis, style: style);

    final who = Row(
      children: [
        if (name == null)
          CircleAvatar(
            radius: 18,
            backgroundColor: avatarColor,
            child: Icon(Icons.person_outline_rounded, size: 20, color: cs.onSurface),
          )
        else
          MemberAvatarView(name: shownName, size: 36, background: avatarColor, foreground: cs.onSurface),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(shownName, LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600, height: 1.35)),
              line(detail, LuminaFaithDesignSystem.interText(13, height: 1.35, color: cs.onSurfaceVariant), lines: 2),
            ],
          ),
        ),
      ],
    );
    final button = CheerButton(
      emoji: emoji,
      label: actionLabel,
      isActive: isActive,
      background: background,
      foreground: foreground,
      onPressed: onAction,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Little room or large text: the button goes below the name.
        if (constraints.maxWidth < MediaQuery.textScalerOf(context).scale(270)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [who, button],
          );
        }
        return Row(children: [Expanded(child: who), const SizedBox(width: 12), button]);
      },
    );
  }
}

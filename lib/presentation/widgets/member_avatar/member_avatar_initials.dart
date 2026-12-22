import 'package:material_ui/material_ui.dart';

/// Initials on a solid circle, the fallback of [MemberAvatarView].
class MemberAvatarInitials extends StatelessWidget {
  final String initials;
  final double size;
  final Color background;
  final Color foreground;

  const MemberAvatarInitials({
    super.key,
    required this.initials,
    required this.size,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: background,
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: foreground,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

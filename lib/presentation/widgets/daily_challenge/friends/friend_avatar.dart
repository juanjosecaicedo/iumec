import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../design_system.dart';
import '../../../providers/member_session_provider.dart';
import '../../member_avatar/member_avatar_view.dart';

/// A player: the member with their own picture, the rest with their initials
/// on a tone that is always the same for each.
class FriendAvatar extends StatelessWidget {
  final int id;
  final String name;
  final bool isMe;
  final double size;
  final Color? ring;

  const FriendAvatar({super.key, required this.id, required this.name, this.isMe = false, this.size = 40, this.ring});

  @override
  Widget build(BuildContext context) {
    final me = isMe ? context.watch<MemberSessionProvider>().profile : null;
    final border = ring == null ? 0.0 : 3.0;
    final face = MemberAvatarView(
      name: me?.fullName ?? name,
      url: me?.avatarUrl,
      size: size - border * 2,
      background: LuminaFaithDesignSystem.wordTone(id),
      foreground: Colors.white,
    );
    if (ring == null) return face;
    return Container(padding: EdgeInsets.all(border), decoration: BoxDecoration(color: ring, shape: BoxShape.circle), child: face);
  }
}

/// A place in a team nobody has taken yet.
class FriendEmptySeat extends StatelessWidget {
  final double size;
  final Color color;

  const FriendEmptySeat({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          painter: _SeatPainter(color.withValues(alpha: .7)),
          child: SizedBox.square(
            dimension: size,
            child: Center(child: Text('+', textScaler: TextScaler.noScaling, style: GamePalette.text(size * .42, weight: FontWeight.w700, height: 1, color: color))),
          ),
        ),
      );
}

class _SeatPainter extends CustomPainter {
  final Color color;

  const _SeatPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    const dashes = 14, turn = 6.283185307179586;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc((Offset.zero & size).deflate(1), i * turn / dashes, turn / dashes * .6, false, paint);
    }
  }

  @override
  bool shouldRepaint(_SeatPainter old) => old.color != color;
}

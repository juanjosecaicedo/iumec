import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import 'friend_avatar.dart';

/// Someone sitting in a team, or invited to it.
typedef FriendSeat = ({int id, String name, bool isMe, bool waiting});

/// The places of a team: who is in, who was invited (fainter) and the ones
/// still free.
class FriendSeats extends StatelessWidget {
  final List<FriendSeat> seats;
  final int size;
  final double seatSize;
  final Color ink;

  const FriendSeats({super.key, required this.seats, required this.size, this.seatSize = 42, required this.ink});

  /// More free places than these say nothing new.
  static const int _most = 8;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 6, runSpacing: 6, children: [
        for (final s in seats)
          Opacity(
            opacity: s.waiting ? .55 : 1,
            child: GameAnimated(
              GameMove.pop,
              key: ValueKey(s.id),
              child: FriendAvatar(id: s.id, name: s.name, isMe: s.isMe, size: seatSize),
            ),
          ),
        for (var i = seats.length; i < math.min(size, math.max(_most, seats.length)); i++) FriendEmptySeat(size: seatSize, color: ink),
      ]);
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';
import 'friend_date_box.dart';
import 'friend_labels.dart';

/// How long it lasts: one, two or four weeks at a touch, or exact dates.
class FriendDatesField extends StatelessWidget {
  final Color tone;
  final DateTime start;
  final DateTime end;
  final int minDays;
  final int maxDays;
  final void Function(DateTime start, DateTime end) onChanged;

  const FriendDatesField({super.key, required this.tone, required this.start, required this.end, required this.minDays, required this.maxDays, required this.onChanged});

  int get _days => end.difference(start).inDays + 1;

  Future<void> _pick(BuildContext context, bool isStart) async {
    final tomorrow = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? start : end,
      firstDate: isStart ? tomorrow : start.add(Duration(days: minDays - 1)),
      lastDate: isStart ? tomorrow.add(const Duration(days: 60)) : start.add(Duration(days: maxDays - 1)),
    );
    if (picked == null) return;
    if (isStart) {
      onChanged(picked, picked.add(Duration(days: _days - 1)));
    } else {
      onChanged(start, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final options = [(7, '1 semana'), (14, '2 semanas'), (30, '1 mes')].where((o) => o.$1 >= minDays && o.$1 <= maxDays);
    Widget option(int days, String label) => TextButton(
          onPressed: () {
            GameFeel.solo(GameSound.tap);
            onChanged(start, start.add(Duration(days: days - 1)));
          },
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            backgroundColor: _days == days ? tone : c.soft,
            foregroundColor: _days == days ? Colors.white : c.ink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: GamePalette.text(15, weight: FontWeight.w700),
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(context.tr(label))),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        for (final (i, (days, label)) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: Semantics(selected: _days == days, child: option(days, label))),
        ],
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: FriendDateBox(label: 'Empieza', date: start, onTap: () => _pick(context, true))),
        const SizedBox(width: 10),
        Expanded(child: FriendDateBox(label: 'Termina', date: end, onTap: () => _pick(context, false))),
      ]),
      const SizedBox(height: 12),
      Text(
        FriendLabels.t(context, 'De {min} a {max} días. Los equipos se arman hasta el día en que empieza.', {'min': minDays, 'max': maxDays}),
        style: GamePalette.text(13, height: 18 / 13, color: c.muted),
      ),
    ]);
  }
}

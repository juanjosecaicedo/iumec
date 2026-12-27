import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../challenge_labels.dart';

/// "Empieza · 28 de diciembre", which opens the calendar.
class FriendDateBox extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const FriendDateBox({super.key, required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: c.line, width: 2)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr(label), style: GamePalette.text(13, color: c.muted)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(ChallengeLabels.monthDay(context, date), style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

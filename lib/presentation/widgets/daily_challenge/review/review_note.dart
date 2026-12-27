import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';

/// "Para meditar": the explanation and its Bible reference.
class ReviewNote extends StatelessWidget {
  final DailyChallengeAnswer answer;

  const ReviewNote({super.key, required this.answer});

  static bool has(DailyChallengeAnswer a) => '${a.explanation ?? ''}${a.reference ?? ''}'.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final explanation = answer.explanation?.trim() ?? '';
    final reference = answer.reference?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('Para meditar'), style: GamePalette.text(14, weight: FontWeight.w700, color: c.muted)),
        if (explanation.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(explanation, style: GamePalette.text(16, height: 1.5, color: c.ink)),
        ],
        if (reference.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.menu_book_outlined, size: 18, color: c.ink),
            const SizedBox(width: 7),
            Expanded(child: Text(reference, style: GamePalette.text(15, weight: FontWeight.w700, color: c.ink))),
          ]),
        ],
      ]),
    );
  }
}

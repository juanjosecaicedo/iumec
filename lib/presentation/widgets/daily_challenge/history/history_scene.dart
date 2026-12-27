import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';

/// How many questions are left to practice, and a button that opens the
/// first one. With none left there is only something to read.
class HistoryScene extends StatelessWidget {
  final int pending;
  final bool wide;
  final VoidCallback onPractice;

  const HistoryScene({super.key, required this.pending, required this.wide, required this.onPractice});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final title = switch (pending) {
      0 => context.tr('¡Estás al día!'),
      1 => context.tr('1 pregunta por practicar'),
      _ => context.tr('{n} preguntas por practicar').replaceAll('{n}', '$pending'),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, wide ? 220 : 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 420 : 260),
            child: Text(title, style: GamePalette.title(wide ? 40 : 25, height: 1.2, color: dawn.ink)),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr(pending == 0 ? 'Toca una pregunta para repasarla.' : 'Es práctica: no suma puntos ni racha.'),
            style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w600, color: dawn.ink),
          ),
          if (pending > 0) ...[
            SizedBox(height: wide ? 16 : 12),
            FilledButton.icon(
              onPressed: () {
                GameFeel.solo(GameSound.tap);
                onPractice();
              },
              style: FilledButton.styleFrom(
                minimumSize: Size(0, wide ? 58 : 50),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                backgroundColor: dawn.action,
                foregroundColor: dawn.onAction,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                textStyle: GamePalette.text(17, weight: FontWeight.w800),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              label: Text(context.tr('Practicar ahora')),
            ),
          ],
        ]),
      ),
    );
  }
}

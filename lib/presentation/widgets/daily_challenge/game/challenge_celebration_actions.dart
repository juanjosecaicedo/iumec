import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/stage/game_button.dart';
import '../badges/badge_look.dart';

/// "Compartir" (when the celebration is worth sharing) and "Continuar".
class ChallengeCelebrationActions extends StatelessWidget {
  final ChallengeEvent event;

  const ChallengeCelebrationActions({super.key, required this.event});

  /// What gets shared: the achievement and the app's name. A spent freeze is
  /// not something to share.
  static String? shareText(BuildContext context, ChallengeEvent event) {
    final text = switch (event.type) {
      ChallengeEvent.milestone => context.tr('¡Llevo {n} días seguidos en el reto diario de {app}!').replaceAll('{n}', '${event.days}'),
      ChallengeEvent.badgeEarned => context
          .tr('¡Gané la insignia «{badge}» en el reto diario de {app}!')
          .replaceAll('{badge}', '${event.name ?? ''} ${BadgeLook.roman(event.level)}'.trim()),
      _ => null,
    };
    return text?.replaceAll('{app}', AppConstants.appName);
  }

  @override
  Widget build(BuildContext context) {
    final text = shareText(context, event);
    final close = GameButton(
      label: context.tr('Continuar'),
      color: Colors.white,
      textColor: GamePalette.inkOnWhite,
      onPressed: () => Navigator.of(context).pop(),
    );
    if (text == null) return close;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      close,
      const SizedBox(height: 6),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white, textStyle: GamePalette.text(15, weight: FontWeight.w700)),
          onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
          child: Text(context.tr('Compartir')),
        ),
      ),
    ]);
  }
}

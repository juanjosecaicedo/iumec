import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';

/// "Compartir" (when the celebration is worth sharing) and "Continuar".
class ChallengeCelebrationActions extends StatelessWidget {
  final ChallengeEvent event;

  const ChallengeCelebrationActions({super.key, required this.event});

  static const _roman = ['I', 'II', 'III', 'IV', 'V'];

  /// What gets shared: the achievement and the app's name. A spent freeze is
  /// not something to share.
  static String? shareText(BuildContext context, ChallengeEvent event) {
    final text = switch (event.type) {
      ChallengeEvent.milestone => context.tr('¡Llevo {n} días seguidos en el reto diario de {app}!').replaceAll('{n}', '${event.days}'),
      ChallengeEvent.badgeEarned => context
          .tr('¡Gané la insignia «{badge}» en el reto diario de {app}!')
          .replaceAll('{badge}', '${event.name ?? ''} ${_roman[((event.level ?? 1) - 1).clamp(0, 4)]}'.trim()),
      ChallengeEvent.chestOpened => context.tr('¡Completé todas las misiones de hoy en el reto diario de {app}!'),
      _ => null,
    };
    return text?.replaceAll('{app}', AppConstants.appName);
  }

  @override
  Widget build(BuildContext context) {
    final text = shareText(context, event);
    final close = FilledButton(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
      onPressed: () => Navigator.of(context).pop(),
      child: Text(context.tr('Continuar')),
    );
    if (text == null) return close;

    return Row(children: [
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54)),
        onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
        icon: const Icon(LucideIcons.share2, size: 18),
        label: Text(context.tr('Compartir')),
      ),
      const SizedBox(width: 10),
      Expanded(child: close),
    ]);
  }
}

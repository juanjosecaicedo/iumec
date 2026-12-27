import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';

/// App bar menu of the ranking: whether the member appears in it.
class ChallengeRankMenu extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankMenu({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final hidden = provider.ranking?.hidden ?? false;
    return PopupMenuButton<bool>(
      tooltip: context.tr('Opciones'),
      icon: const Icon(Icons.more_vert, size: 22, color: Colors.white),
      enabled: !provider.savingVisibility,
      onSelected: (wasHidden) => setChallengeRankHidden(context, provider, !wasHidden),
      itemBuilder: (context) => [
        CheckedPopupMenuItem<bool>(
          value: hidden,
          checked: !hidden,
          child: Text(context.tr('Aparecer en el ranking')),
        ),
      ],
    );
  }
}

/// Saves the choice and tells the member what changed (or why it failed).
Future<void> setChallengeRankHidden(BuildContext context, DailyChallengeExtrasProvider provider, bool hidden) async {
  final messenger = ScaffoldMessenger.of(context);
  final error = await provider.setRankingHidden(hidden);
  if (!context.mounted) return;
  final text = error ?? (hidden ? 'Ya no apareces en el ranking.' : 'Vuelves a aparecer en el ranking.');
  messenger.showSnackBar(SnackBar(content: Text(context.tr(text))));
}

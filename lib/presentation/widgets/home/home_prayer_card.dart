import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';
import 'home_community_author.dart';
import 'home_community_card.dart';

class HomePrayerCard extends StatelessWidget {
  final PrayerRequest request;
  final VoidCallback? onPray;
  final VoidCallback onOpen;
  final VoidCallback onViewAll;

  const HomePrayerCard({
    super.key,
    required this.request,
    required this.onPray,
    required this.onOpen,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = request.prayersCount;
    return HomeCommunityCard(
      kind: context.tr('Petición de oración'),
      category: [
        if (request.isUrgent) context.tr('Urgente'),
        if (request.categoryLabel.isNotEmpty) request.categoryLabel,
      ].join(' · '),
      title: request.title,
      titleStyle: LuminaFaithDesignSystem.titleText(19, height: 1.32),
      text: request.description,
      textLines: 2,
      author: HomeCommunityAuthor(
        name: request.isAnonymous ? null : (request.authorName ?? context.tr('Miembro de la iglesia')),
        detail: switch (count) {
          0 => context.tr('Sé el primero en orar'),
          1 => context.tr('1 está orando'),
          _ => context.tr('{n} están orando').replaceAll('{n}', '$count'),
        },
        emoji: '🙏',
        actionLabel: context.tr(request.hasPrayed ? 'Orando' : 'Estoy orando'),
        isActive: request.hasPrayed,
        background: cs.inverseSurface,
        foreground: cs.onInverseSurface,
        avatarColor: cs.surfaceContainer,
        onAction: onPray,
      ),
      onOpen: onOpen,
      allLabel: context.tr('Ver todas las peticiones'),
      onViewAll: onViewAll,
    );
  }
}

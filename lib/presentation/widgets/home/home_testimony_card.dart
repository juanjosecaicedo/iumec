import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/testimony.dart';
import '../daily_verse/daily_verse_theme_helper.dart';
import 'home_community_author.dart';
import 'home_community_card.dart';

class HomeTestimonyCard extends StatelessWidget {
  final Testimony testimony;
  final VoidCallback? onEncourage;
  final VoidCallback onViewAll;

  const HomeTestimonyCard({
    super.key,
    required this.testimony,
    required this.onEncourage,
    required this.onViewAll,
  });

  static const _categories = {
    'answered_prayer': 'Oración respondida',
    'healing': 'Sanidad',
    'provision': 'Provisión',
    'family': 'Familia',
    'salvation': 'Salvación',
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = testimony.encouragementsCount;
    final category = _categories[testimony.category];
    return HomeCommunityCard(
      filled: true,
      kind: context.tr('Testimonio'),
      category: category == null ? '' : context.tr(category),
      title: testimony.title,
      // The letters of the verse: it is also read as a word of faith.
      titleStyle: DailyVerseThemeHelper.resolveVerseTextStyle(
        fontKey: 'display',
        color: cs.onSurface,
        fontSize: 23,
        height: 1.3,
      ),
      text: testimony.content,
      textLines: 3,
      author: HomeCommunityAuthor(
        name: testimony.isAnonymous ? null : (testimony.authorName ?? context.tr('Miembro de la iglesia')),
        detail: switch (count) {
          0 => context.tr('Sé el primero en dar gloria'),
          1 => context.tr('1 dio gloria a Dios'),
          _ => context.tr('{n} dieron gloria a Dios').replaceAll('{n}', '$count'),
        },
        actionLabel: context.tr('Gloria a Dios'),
        isActive: testimony.hasEncouraged,
        background: cs.surface,
        foreground: cs.onSurface,
        avatarColor: cs.surfaceContainerHighest,
        onAction: onEncourage,
      ),
      onOpen: onViewAll,
      allLabel: context.tr('Ver todos los testimonios'),
      onViewAll: onViewAll,
    );
  }
}

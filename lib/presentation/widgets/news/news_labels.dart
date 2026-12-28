import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news_engagement.dart';
import '../../providers/news_provider.dart';

/// Shared texts of the news: categories, filters and totals.
abstract final class NewsLabels {
  /// Null for categories the app does not know.
  static String? category(BuildContext context, String? key) => switch (key) {
    'announcement' => context.tr('Anuncio'),
    'event' => context.tr('Evento'),
    'campaign' => context.tr('Campaña'),
    'testimony' => context.tr('Testimonio'),
    'internal' => context.tr('Interno'),
    _ => null,
  };

  static String filter(BuildContext context, String key) => switch (key) {
    'announcement' => context.tr('Anuncios'),
    'event' => context.tr('Eventos'),
    'campaign' => context.tr('Campañas'),
    'testimony' => context.tr('Testimonios'),
    NewsProvider.savedFilter => context.tr('Guardadas'),
    _ => context.tr('Todas'),
  };

  /// "Le gusta a ti, Marta y 22 más".
  static String likes(BuildContext context, NewsEngagement e) {
    if (e.likesCount == 0) return context.tr('Sé la primera persona en reaccionar');
    final names = [if (e.isLiked) context.tr('ti'), ...e.likedBy].take(2).toList();
    final others = e.likesCount - names.length;
    if (names.isEmpty) return '${e.likesCount} ${context.tr('me gusta')}';
    if (others > 0) {
      return context
          .tr('Le gusta a {names} y {n} más')
          .replaceAll('{names}', names.join(', '))
          .replaceAll('{n}', '$others');
    }
    return context.tr('Le gusta a {names}').replaceAll('{names}', names.join(' ${context.tr('y')} '));
  }

  static String viewComments(BuildContext context, int count) => count == 1
      ? context.tr('Ver 1 comentario')
      : context.tr('Ver los {n} comentarios').replaceAll('{n}', '$count');
}

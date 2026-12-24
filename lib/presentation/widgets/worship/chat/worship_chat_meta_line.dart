import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';

/// "Dom 6 dic · 6 personas" under the title of a service chat, or
/// "6 integrantes" under a team's.
class WorshipChatMetaLine extends StatelessWidget {
  final WorshipChatSubjectMeta meta;
  /// The bar paints it in the brand green; elsewhere it stays gray.
  final Color? color;

  const WorshipChatMetaLine(this.meta, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final n = meta.peopleCount;
    final startsAt = meta.startsAt;
    return Text(
      startsAt == null
          ? '$n ${context.tr(n == 1 ? 'integrante' : 'integrantes')}'
          : '${worshipChatMetaDay(startsAt, locale)} · $n '
                '${context.tr(n == 1 ? 'persona' : 'personas')}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

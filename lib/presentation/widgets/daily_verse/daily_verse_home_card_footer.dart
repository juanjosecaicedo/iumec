import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_verse.dart';
import 'daily_verse_video_thumb.dart';

/// Opens the story: the video's picture, who shares the verse and their church.
class DailyVerseHomeCardFooter extends StatelessWidget {
  final DailyVerse verse;
  final VoidCallback onOpen;

  const DailyVerseHomeCardFooter({super.key, required this.verse, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = verse.memberName?.trim() ?? '';
    final church = verse.memberChurchName?.trim() ?? '';
    return Material(
      color: cs.surfaceContainer,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
          // Little room or large text: the name matters more than the label.
          child: LayoutBuilder(builder: (context, constraints) => Row(
            children: [
              if (verse.hasVideo) DailyVerseVideoThumb(url: verse.thumbnailUrl) else const SizedBox(width: 4),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600, height: 1.3),
                      ),
                    if (church.isNotEmpty)
                      Text(
                        church,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LuminaFaithDesignSystem.interText(13, height: 1.3, color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(230))
                Text(
                  context.tr(verse.hasVideo ? 'Ver historia' : 'Leer historia'),
                  style: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
                ),
              Icon(Icons.chevron_right_rounded, size: 20, color: cs.onSurface),
            ],
          )),
        ),
      ),
    );
  }
}

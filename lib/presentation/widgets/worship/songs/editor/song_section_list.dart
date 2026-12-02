import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/song_sections.dart';
import 'song_duplicate_banner.dart';
import 'song_section_card.dart';
import 'song_section_fields.dart';

/// The section boxes of the editor. Rebuilds as names are typed so sections
/// sharing a name are flagged in red before trying to save.
class SongSectionList extends StatelessWidget {
  final List<SongSectionFields> sections;
  final ValueChanged<SongSectionFields> onFocus;
  final ValueChanged<SongSectionFields>? onRemove;

  const SongSectionList({
    super.key,
    required this.sections,
    required this.onFocus,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([for (final s in sections) s.name]),
      builder: (context, _) {
        final names = [for (final s in sections) s.name.text];
        final duplicates = SongSections.duplicateIndexes(names).toSet();
        final labels = {for (final i in duplicates) names[i].trim()};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (labels.isNotEmpty) SongDuplicateBanner(names: labels.toList()),
            for (var i = 0; i < sections.length; i++)
              SongSectionCard(
                key: ObjectKey(sections[i]),
                fields: sections[i],
                duplicate: duplicates.contains(i),
                onFocus: () => onFocus(sections[i]),
                onRemove: onRemove == null
                    ? null
                    : () => onRemove!(sections[i]),
              ),
          ],
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import 'challenge_sections.dart';

/// The module's menu on computers: a 240 px column with the sections.
class ChallengeSideNav extends StatelessWidget {
  final List<ChallengeSection> sections;
  final ChallengeSection current;
  final ValueChanged<ChallengeSection> onSelect;

  const ChallengeSideNav({super.key, required this.sections, required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: 240,
      child: ListView(padding: const EdgeInsets.fromLTRB(14, 24, 14, 24), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
          child: Text(context.tr('Reto diario'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        for (final s in sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: s == current ? cs.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              child: InkWell(
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
                onTap: () => onSelect(s),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    s.icon(s == current ? cs.primary : cs.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Text(s.label(context), style: TextStyle(
                      fontSize: 14,
                      fontWeight: s == current ? FontWeight.w700 : FontWeight.w500,
                      color: s == current ? cs.primary : cs.onSurface,
                    )),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// The module's menu on landscape tablets: a row of chips above the section.
class ChallengeSectionTabs extends StatelessWidget {
  final List<ChallengeSection> sections;
  final ChallengeSection current;
  final ValueChanged<ChallengeSection> onSelect;

  const ChallengeSectionTabs({super.key, required this.sections, required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final s = sections[i];
          final on = s == current;
          return ChoiceChip(
            selected: on,
            showCheckmark: false,
            avatar: s.icon(on ? cs.primary : cs.onSurfaceVariant, size: 18),
            label: Text(s.label(context)),
            onSelected: (_) => onSelect(s),
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_opportunity.dart';

import '../../../core/l10n/app_strings.dart';
class OpportunitySkillsAndDescription extends StatelessWidget {
  final VolunteerOpportunity opportunity;

  const OpportunitySkillsAndDescription({super.key, required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium!.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      letterSpacing: 0.5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (opportunity.requiredSkills.isNotEmpty) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          Text(context.tr('Habilidades requeridas'), style: labelStyle),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: opportunity.requiredSkills
                .map(
                  (s) => Chip(
                    label: Text(s),
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerLow,
                  ),
                )
                .toList(),
          ),
        ],
        if (opportunity.description?.isNotEmpty ?? false) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          Text(context.tr('Descripción'), style: labelStyle),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          if (RegExp(r'<[^>]+>').hasMatch(opportunity.description!))
            Html(
              data: opportunity.description!,
              style: {
                'body': Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  fontSize: FontSize(14.0),
                  color: Theme.of(context).colorScheme.onSurface,
                  fontFamily: 'Inter',
                ),
                'p': Style(margin: Margins.only(bottom: 4)),
              },
            )
          else
            Text(
              opportunity.description!,
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
        ],
      ],
    );
  }
}

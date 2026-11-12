import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_opportunity.dart';

class OpportunitySkillsAndDescription extends StatelessWidget {
  final VolunteerOpportunity opportunity;

  const OpportunitySkillsAndDescription({super.key, required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final labelStyle = LuminaFaithDesignSystem.labelMd.copyWith(
      color: LuminaFaithDesignSystem.secondary,
      letterSpacing: 0.5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (opportunity.requiredSkills.isNotEmpty) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          Text('Habilidades requeridas', style: labelStyle),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: opportunity.requiredSkills
                .map(
                  (s) => Chip(
                    label: Text(s),
                    backgroundColor:
                        LuminaFaithDesignSystem.surfaceContainerLow,
                  ),
                )
                .toList(),
          ),
        ],
        if (opportunity.description?.isNotEmpty ?? false) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          Text('Descripción', style: labelStyle),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          if (RegExp(r'<[^>]+>').hasMatch(opportunity.description!))
            Html(
              data: opportunity.description!,
              style: {
                'body': Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  fontSize: FontSize(14.0),
                  color: LuminaFaithDesignSystem.onBackground,
                  fontFamily: 'Inter',
                ),
                'p': Style(margin: Margins.only(bottom: 4)),
              },
            )
          else
            Text(
              opportunity.description!,
              style: LuminaFaithDesignSystem.bodyMd,
            ),
        ],
      ],
    );
  }
}

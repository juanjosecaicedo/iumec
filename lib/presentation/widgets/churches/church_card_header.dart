import 'package:material_ui/material_ui.dart';
import '../../../core/utils/color_utils.dart';
import '../../../domain/entities/church.dart';
import 'church_card_logo.dart';
import '../../../design_system.dart';

class ChurchCardHeader extends StatelessWidget {
  final Church church;
  const ChurchCardHeader({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = parseHexColor(
      church.color,
      fallback: Theme.of(context).colorScheme.primary,
    );
    final addressText = [
      church.address,
      church.city,
    ].where((s) => s != null && s.trim().isNotEmpty).join(', ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChurchCardLogo(church: church, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      church.name,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: LuminaFaithDesignSystem.textPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      addressText.isNotEmpty
                          ? addressText
                          : (church.state ?? 'Sede Oficial IUMEC'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

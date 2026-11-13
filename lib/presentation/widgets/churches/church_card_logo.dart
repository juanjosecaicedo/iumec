import 'package:material_ui/material_ui.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church.dart';

class ChurchCardLogo extends StatelessWidget {
  final Church church;
  final Color color;

  const ChurchCardLogo({super.key, required this.church, required this.color});

  @override
  Widget build(BuildContext context) {
    final abbr = churchAbbreviation(church.name);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: church.logoUrl != null && church.logoUrl!.isNotEmpty
          ? Image.network(
              church.logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  abbr,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                abbr,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
    );
  }
}

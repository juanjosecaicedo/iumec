import 'package:material_ui/material_ui.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church.dart';

/// The church's logo, or its initials on a neutral tile. [onDark] is for the
/// tile on the dark "nearest church" card.
class ChurchCardLogo extends StatelessWidget {
  final Church church;
  final double size;
  final bool onDark;

  const ChurchCardLogo({
    super.key,
    required this.church,
    this.size = 44,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = onDark ? cs.surface : cs.surfaceContainer;
    final initials = Center(
      child: Text(
        churchAbbreviation(church.name),
        style: TextStyle(
          color: cs.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.3,
        ),
      ),
    );
    final logo = church.logoUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      clipBehavior: Clip.antiAlias,
      child: logo != null && logo.isNotEmpty
          ? Image.network(webHtmlElementStrategy: WebHtmlElementStrategy.fallback, 
              logo,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initials,
            )
          : initials,
    );
  }
}

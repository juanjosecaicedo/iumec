import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// 44px church badge for the church picker: shows the church logo when it
/// has one, otherwise (or if it fails to load) the default building icon.
class RegistrationChurchLogo extends StatelessWidget {
  final String? logoUrl;
  final bool selected;

  const RegistrationChurchLogo({
    super.key,
    required this.logoUrl,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final url = logoUrl?.trim() ?? '';
    final fallback = Container(
      color: selected ? cs.surface : cs.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.home_work_outlined,
        color: selected ? cs.primary : cs.onSurface,
      ),
    );

    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: url.isEmpty ? null : Border.all(color: cs.outlineVariant),
      ),
      child: url.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

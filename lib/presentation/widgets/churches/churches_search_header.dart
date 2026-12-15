import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/church_selector_provider.dart';
import 'churches_search_bar.dart';
import 'churches_view_toggle.dart';

/// Title, count, search box and (on narrow windows) the list/map switch.
class ChurchesSearchHeader extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool showViewToggle;

  const ChurchesSearchHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.showViewToggle,
  });

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final cs = Theme.of(context).colorScheme;
    final total = context.select<ChurchSelectorProvider, int>((p) => p.total);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(margin, 20, margin, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Sedes'),
            style: textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 28,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total > 0
                ? '$total ${context.tr('casas de oración')} · ${context.tr('encuentra la más cercana')}'
                : context.tr('Encuentra una casa de oración cerca de ti'),
            style: textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          ChurchesSearchBar(
            searchController: searchController,
            onSearchChanged: onSearchChanged,
          ),
          if (showViewToggle) ...[
            const SizedBox(height: 12),
            const ChurchesViewToggle(),
          ],
        ],
      ),
    );
  }
}

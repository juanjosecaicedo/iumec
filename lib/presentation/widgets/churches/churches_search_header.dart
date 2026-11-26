import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'churches_search_bar.dart';

import '../../../core/l10n/app_strings.dart';
class ChurchesSearchHeader extends StatelessWidget {
  final int totalChurches;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const ChurchesSearchHeader({
    super.key,
    required this.totalChurches,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final double margin = LuminaFaithDesignSystem.getPageMargin(context);
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin,
        LuminaFaithDesignSystem.spaceMd,
        margin,
        LuminaFaithDesignSystem.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Nuestras Sedes'),
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('Encuentra una casa de oración cerca de ti'),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Text(
                  '$totalChurches Sedes',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ChurchesSearchBar(
            searchController: searchController,
            onSearchChanged: onSearchChanged,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

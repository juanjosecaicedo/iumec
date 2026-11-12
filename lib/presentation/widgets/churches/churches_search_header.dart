import 'package:flutter/material.dart';
import '../../../design_system.dart';
import 'churches_search_bar.dart';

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nuestras Sedes',
                    style: LuminaFaithDesignSystem.headlineMd.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Encuentra una casa de oración cerca de ti',
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      color: const Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  '$totalChurches Sedes',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF334155),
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

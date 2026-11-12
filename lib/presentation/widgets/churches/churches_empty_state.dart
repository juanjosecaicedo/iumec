import 'package:flutter/material.dart';
import '../../../design_system.dart';

class ChurchesEmptyState extends StatelessWidget {
  final bool hasQuery;
  const ChurchesEmptyState({super.key, required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                size: 32,
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery
                  ? 'No se encontraron iglesias'
                  : 'No hay iglesias disponibles',
              style: LuminaFaithDesignSystem.bodyLg.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              Text(
                'Intenta buscar con otros términos.',
                style: LuminaFaithDesignSystem.bodySm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

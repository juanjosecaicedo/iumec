import 'package:flutter/material.dart';
import '../../../design_system.dart';

class HomeFeaturedEventEmptyCard extends StatelessWidget {
  final VoidCallback onViewChurches;
  const HomeFeaturedEventEmptyCard({super.key, required this.onViewChurches});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: Color(0xFFB45309),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próximas Actividades Especiales',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sin eventos públicos por ahora. Conoce los cultos semanales.',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onViewChurches,
            child: const Text(
              'Ver Sedes',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../design_system.dart';

class HomeFeaturedNewsEmptyCard extends StatelessWidget {
  final VoidCallback onExplore;
  const HomeFeaturedNewsEmptyCard({super.key, required this.onExplore});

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
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: Color(0xFF1D4ED8),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Boletín & Comunicados ${AppConstants.appName}',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Entérate de anuncios oficiales, testimonios y proyectos.',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onExplore,
            child: const Text(
              'Explorar',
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


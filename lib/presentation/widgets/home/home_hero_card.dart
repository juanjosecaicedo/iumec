import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../providers/churches_provider.dart';
import 'home_hero_footer.dart';

class HomeHeroCard extends StatelessWidget {
  final VoidCallback onViewSchedules;
  const HomeHeroCard({super.key, required this.onViewSchedules});

  @override
  Widget build(BuildContext context) {
    final churches = context.watch<ChurchesProvider>().churches;
    final nextServiceLabel = getNextServiceLabel(churches);

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E5200), Color(0xFF2A6C00), Color(0xFF164100)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF164100).withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(
                        LuminaFaithDesignSystem.radiusFull,
                      ),
                    ),
                    child: Text(
                      'IUMEC • CASA DE ORACIÓN',
                      style: LuminaFaithDesignSystem.labelMd.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Text(
                    '+Palabra +Fe +Acción',
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Bienvenidos a Casa',
                style: LuminaFaithDesignSystem.headlineLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Encuentra tu lugar de crecimiento espiritual, comunión fraternal y servicio en nuestras sedes.',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              HomeHeroFooter(
                nextServiceLabel: nextServiceLabel,
                onViewSchedules: onViewSchedules,
              ),
            ],
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}

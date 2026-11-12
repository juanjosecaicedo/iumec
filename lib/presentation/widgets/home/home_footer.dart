import 'package:flutter/material.dart';
import '../../../design_system.dart';

class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ClipOval(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: Image(
                    image: AssetImage('assets/logo.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Iglesia Unión Misionera Evangélica Colombia',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: LuminaFaithDesignSystem.secondary.withValues(
                    alpha: 0.8,
                  ),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Palabra • Fe • Acción',
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.5),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}


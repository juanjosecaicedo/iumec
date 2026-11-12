import 'package:flutter/material.dart';
import '../../../design_system.dart';

class DocumentLookupHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const DocumentLookupHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A6C00), Color(0xFF4DB806)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2A6C00).withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.badge_outlined, color: Colors.white, size: 26),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: LuminaFaithDesignSystem.headlineMd.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            color: LuminaFaithDesignSystem.secondary,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

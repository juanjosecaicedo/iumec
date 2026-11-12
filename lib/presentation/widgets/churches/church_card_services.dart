import 'package:flutter/material.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church_service.dart';

class ChurchCardServices extends StatelessWidget {
  final List<ChurchService> services;
  const ChurchCardServices({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final chips = groupChurchServices(services);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CULTOS Y REUNIONES:',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        if (chips.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              final isPrimary =
                  index == 0 || text.toLowerCase().contains('domingo');
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPrimary
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isPrimary
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                    color: isPrimary
                        ? const Color(0xFF065F46)
                        : const Color(0xFF334155),
                  ),
                ),
              );
            }).toList(),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Text(
              'Horarios a consultar en sede',
              style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
            ),
          ),
      ],
    );
  }
}

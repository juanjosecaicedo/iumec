import 'package:flutter/material.dart';
import '../../../core/utils/color_utils.dart';
import '../../../domain/entities/church.dart';
import 'church_card_logo.dart';

class ChurchCardHeader extends StatelessWidget {
  final Church church;
  const ChurchCardHeader({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final color = parseHexColor(
      church.color,
      fallback: const Color(0xFF2A6C00),
    );
    final addressText = [
      church.address,
      church.city,
    ].where((s) => s != null && s.trim().isNotEmpty).join(', ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChurchCardLogo(church: church, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      church.name,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      addressText.isNotEmpty
                          ? addressText
                          : (church.state ?? 'Sede Oficial IUMEC'),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

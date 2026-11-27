import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church_service.dart';
import 'service_exception_banner_widget.dart';

class ChurchCardServices extends StatelessWidget {
  final List<ChurchService> services;
  const ChurchCardServices({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final chips = groupChurchServices(services);
    final cs = Theme.of(context).colorScheme;
    final firstExcService = services
        .where((s) => s.hasUpcomingException)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('CULTOS Y REUNIONES:'),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        if (chips.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips.asMap().entries.map((entry) {
              final isPrimary =
                  entry.key == 0 ||
                  entry.value.toLowerCase().contains('domingo');
              return _buildChip(cs, entry.value, isPrimary);
            }).toList(),
          )
        else
          _buildChip(cs, context.tr('Horarios a consultar en sede'), false),
        if (firstExcService != null)
          ServiceExceptionBannerWidget(
            exception: firstExcService.nextException!,
          ),
      ],
    );
  }

  Widget _buildChip(ColorScheme cs, String text, bool isPrimary) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: isPrimary ? cs.surfaceContainer : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: isPrimary ? cs.outline : cs.outlineVariant),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
        color: isPrimary ? cs.onSurface : cs.onSurfaceVariant,
      ),
    ),
  );
}

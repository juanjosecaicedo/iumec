import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_service.dart';
import 'church_service_day_card.dart';

class ChurchServicesScheduleWidget extends StatefulWidget {
  final List<ChurchService> services;
  final Color churchColor;

  const ChurchServicesScheduleWidget({super.key, required this.services, required this.churchColor});

  @override
  State<ChurchServicesScheduleWidget> createState() => _ChurchServicesScheduleWidgetState();
}

class _ChurchServicesScheduleWidgetState extends State<ChurchServicesScheduleWidget> {
  int? _selectedDay;

  Map<int, List<ChurchService>> _groupServices() {
    final map = <int, List<ChurchService>>{};
    for (final s in widget.services) {
      map.putIfAbsent(s.day, () => []).add(s);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.startTime.compareTo(b.startTime));
    }
    return Map.fromEntries(map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.services.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final grouped = _groupServices();
    final days = grouped.keys.toList();
    final today = DateTime.now().weekday;
    final visibleDays = _selectedDay != null && grouped.containsKey(_selectedDay) ? [_selectedDay!] : days;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, cs),
          if (days.length > 1) ...[const SizedBox(height: 12), _buildDayFilters(context, days, grouped, today)],
          const SizedBox(height: 14),
          ...visibleDays.map((day) => ChurchServiceDayCard(
            day: day,
            dayName: grouped[day]!.first.dayName,
            services: grouped[day]!,
            isToday: day == today,
            churchColor: widget.churchColor,
          )),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme cs) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Horarios de Servicios'), style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(context.tr('Agenda semanal de cultos y reuniones'), style: Theme.of(context).textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull), border: Border.all(color: cs.outlineVariant)),
        child: Text('${widget.services.length} ${context.tr('Cultos').toLowerCase()}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface)),
      ),
    ],
  );

  Widget _buildDayFilters(BuildContext context, List<int> days, Map<int, List<ChurchService>> grouped, int today) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(context.tr('Todos')), selected: _selectedDay == null, onSelected: (_) => setState(() => _selectedDay = null)),
            ),
            ...days.map((day) {
              final label = context.tr(grouped[day]!.first.dayName);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(day == today ? '$label • ${context.tr('Hoy')}' : label), selected: _selectedDay == day, onSelected: (_) => setState(() => _selectedDay = day)),
              );
            }),
          ],
        ),
      );
}

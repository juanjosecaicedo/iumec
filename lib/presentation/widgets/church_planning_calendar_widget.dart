import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/public_event.dart';
import '../providers/church_planning_provider.dart';

import '../../core/l10n/app_strings.dart';
class ChurchPlanningCalendarWidget extends StatefulWidget {
  final Church church;
  final String documentNumber;

  const ChurchPlanningCalendarWidget({
    super.key,
    required this.church,
    required this.documentNumber,
  });

  @override
  State<ChurchPlanningCalendarWidget> createState() =>
      _ChurchPlanningCalendarWidgetState();
}

class _ChurchPlanningCalendarWidgetState
    extends State<ChurchPlanningCalendarWidget> {
  late final ChurchPlanningProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = sl<ChurchPlanningProvider>();
    _provider.initDates();
    _provider.loadPlanning(
      churchId: int.tryParse(widget.church.id) ?? 0,
      documentNumber: widget.documentNumber,
    );
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Color _parseChurchColor() {
    try {
      final hex = widget.church.color?.replaceAll('#', '') ?? '2A6C00';
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Theme.of(context).colorScheme.primary;
    }
  }

  void _showMonthYearPicker(BuildContext context) {
    final current = _provider.displayedMonth;
    int selectedYear = current.year;
    int selectedMonth = current.month;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final months = [
              'Enero',
              'Febrero',
              'Marzo',
              'Abril',
              'Mayo',
              'Junio',
              'Julio',
              'Agosto',
              'Septiembre',
              'Octubre',
              'Noviembre',
              'Diciembre',
            ];

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('Seleccionar Mes y Año'),
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Selector de Año
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setModalState(() => selectedYear -= 1),
                      ),
                      Text(
                        selectedYear.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setModalState(() => selectedYear += 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Grid de Meses
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: 12,
                    itemBuilder: (context, idx) {
                      final monthNum = idx + 1;
                      final isSel = monthNum == selectedMonth;
                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _provider.setMonth(
                            monthNum,
                            selectedYear,
                            churchId: int.tryParse(widget.church.id) ?? 0,
                            documentNumber: widget.documentNumber,
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel
                                ? Colors.black
                                : Theme.of(context).colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            months[idx],
                            style: TextStyle(
                              color: isSel
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: isSel
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final churchColor = _parseChurchColor();
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<ChurchPlanningProvider>(
        builder: (context, provider, _) {
          // Si en la configuración se deshabilitó, no mostrar la sección
          if (!provider.enabled) {
            return const SizedBox.shrink();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado de la sección
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Planeación Anual'),
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('Eventos programados para esta iglesia'),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (provider.loading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Tarjeta Calendario Mensual (Idéntica a la imagen adjunta)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header de Navegación: < nov v 2026 v >
                      _buildCalendarHeader(context, provider),

                      const SizedBox(height: 18),

                      // Fila de Días de la Semana: Su Mo Tu We Th Fr Sa
                      _buildWeekDaysHeader(),

                      const SizedBox(height: 12),

                      // Cuadrícula de Días del Mes
                      _buildMonthGrid(provider, churchColor),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Lista de Eventos del Día Seleccionado
              _buildSelectedDayEvents(provider, margin, churchColor),
            ],
          );
        },
      ),
    );
  }

  /// Encabezado tipo `<  nov v   2026 v  >`
  Widget _buildCalendarHeader(
    BuildContext context,
    ChurchPlanningProvider provider,
  ) {
    final monthStr = DateFormat(
      'MMM',
      'es',
    ).format(provider.displayedMonth).toLowerCase();
    final yearStr = provider.displayedMonth.year.toString();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.chevron_left,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () => provider.prevMonth(
            churchId: int.tryParse(widget.church.id) ?? 0,
            documentNumber: widget.documentNumber,
          ),
        ),

        // Centro interactivo con "nov v" y "2026 v"
        InkWell(
          onTap: () => _showMonthYearPicker(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  monthStr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(width: 12),
                Text(
                  yearStr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ],
            ),
          ),
        ),

        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () => provider.nextMonth(
            churchId: int.tryParse(widget.church.id) ?? 0,
            documentNumber: widget.documentNumber,
          ),
        ),
      ],
    );
  }

  /// Días de la semana en formato Su Mo Tu We Th Fr Sa
  Widget _buildWeekDaysHeader() {
    const days = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Grilla mensual con los números de los días
  Widget _buildMonthGrid(ChurchPlanningProvider provider, Color churchColor) {
    final displayed = provider.displayedMonth;
    final firstDayOfMonth = DateTime(displayed.year, displayed.month, 1);
    final daysInMonth = DateTime(displayed.year, displayed.month + 1, 0).day;

    // Domingo = 0 en la fila (Su = 0, Mo = 1, ... Sa = 6)
    final firstWeekdayOffset = firstDayOfMonth.weekday % 7;

    // Días del mes anterior para rellenar
    final prevMonthLastDay = DateTime(displayed.year, displayed.month, 0).day;

    final List<Widget> dayWidgets = [];

    // Celdas previas (mes anterior en gris tenue)
    for (int i = 0; i < firstWeekdayOffset; i++) {
      final prevDayNum = prevMonthLastDay - firstWeekdayOffset + 1 + i;
      final prevDate = DateTime(
        displayed.year,
        displayed.month - 1,
        prevDayNum,
      );
      dayWidgets.add(
        _buildDayCell(
          date: prevDate,
          dayNumber: prevDayNum,
          isCurrentMonth: false,
          isSelected: provider.isSelectedDay(prevDate),
          hasEvents: provider.hasEventsOnDay(prevDate),
          onTap: () => provider.selectDate(prevDate),
        ),
      );
    }

    // Celdas del mes actual
    for (int dayNum = 1; dayNum <= daysInMonth; dayNum++) {
      final date = DateTime(displayed.year, displayed.month, dayNum);
      dayWidgets.add(
        _buildDayCell(
          date: date,
          dayNumber: dayNum,
          isCurrentMonth: true,
          isSelected: provider.isSelectedDay(date),
          hasEvents: provider.hasEventsOnDay(date),
          onTap: () => provider.selectDate(date),
        ),
      );
    }

    // Celdas posteriores (mes siguiente en gris tenue hasta completar múltiplo de 7)
    final remainder = (firstWeekdayOffset + daysInMonth) % 7;
    if (remainder != 0) {
      final trailingDays = 7 - remainder;
      for (int i = 1; i <= trailingDays; i++) {
        final nextDate = DateTime(displayed.year, displayed.month + 1, i);
        dayWidgets.add(
          _buildDayCell(
            date: nextDate,
            dayNumber: i,
            isCurrentMonth: false,
            isSelected: provider.isSelectedDay(nextDate),
            hasEvents: provider.hasEventsOnDay(nextDate),
            onTap: () => provider.selectDate(nextDate),
          ),
        );
      }
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 7,
      mainAxisSpacing: 8,
      crossAxisSpacing: 4,
      childAspectRatio: 1.05,
      children: dayWidgets,
    );
  }

  /// Celda individual del día: pill negro idéntico a la imagen si está seleccionado
  Widget _buildDayCell({
    required DateTime date,
    required int dayNumber,
    required bool isCurrentMonth,
    required bool isSelected,
    required bool hasEvents,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Center(
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Pill negro redondeado como en la imagen para el día seleccionado
            color: isSelected ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                dayNumber.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : (isCurrentMonth ? FontWeight.w500 : FontWeight.w400),
                  color: isSelected
                      ? Colors.white
                      : (isCurrentMonth
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),

              // Dot indicador de evento
              if (hasEvents)
                Positioned(
                  bottom: 2,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : (isCurrentMonth
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurfaceVariant),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lista de eventos planificados para el día seleccionado
  Widget _buildSelectedDayEvents(
    ChurchPlanningProvider provider,
    double margin,
    Color churchColor,
  ) {
    final selectedEvents = provider.eventsForSelectedDate;
    final dateFormatted = DateFormat(
      "EEEE, d 'de' MMMM",
      'es',
    ).format(provider.selectedDate);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateFormatted[0].toUpperCase() + dateFormatted.substring(1),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (selectedEvents.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${selectedEvents.length} ${selectedEvents.length == 1 ? 'evento' : 'eventos'}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          if (selectedEvents.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_available,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    context.tr('No hay eventos programados para este día.'),
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            )
          else
            ...selectedEvents.map((evt) => _buildEventCard(evt, churchColor)),
        ],
      ),
    );
  }

  Widget _buildEventCard(PublicEvent evt, Color churchColor) {
    final timeStart = DateFormat('HH:mm').format(evt.startDate);
    final timeEnd = evt.endDate != null
        ? DateFormat('HH:mm').format(evt.endDate!)
        : null;
    final isDraft = evt.status.toLowerCase() == 'draft';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDraft
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Badge de Horario
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  timeEnd != null ? '$timeStart - $timeEnd' : timeStart,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),

              // Badge de Estado
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDraft ? Theme.of(context).colorScheme.surfaceContainer : Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDraft
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                child: Text(
                  isDraft ? 'Borrador' : 'Confirmado',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDraft
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            evt.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),

          if (evt.location != null && evt.location!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    evt.location!,
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'open_unavailability.dart';

/// "Si ya estás fuera esa semana, márcalo en **Fechas no disponibles**…".
class DeclineUnavailabilityNotice extends StatefulWidget {
  final List<DateTime> serviceDates;
  const DeclineUnavailabilityNotice({super.key, required this.serviceDates});

  @override
  State<DeclineUnavailabilityNotice> createState() => _NoticeState();
}

class _NoticeState extends State<DeclineUnavailabilityNotice> {
  late final _tap = TapGestureRecognizer()
    ..onTap = () => openUnavailability(context, widget.serviceDates);

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, color: cs.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                children: [
                  TextSpan(
                    text:
                        '${context.tr('Si ya estás fuera esa semana, márcalo en')} ',
                  ),
                  TextSpan(
                    text: context.tr('Fechas no disponibles'),
                    recognizer: _tap,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  TextSpan(text: ' ${context.tr('para que no te programen.')}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

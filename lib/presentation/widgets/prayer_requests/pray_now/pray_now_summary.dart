import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/pray_now_provider.dart';
import 'pray_now_stat.dart';

/// End of the session: how many requests the member prayed for.
class PrayNowSummary extends StatelessWidget {
  final PrayNowProvider session;
  const PrayNowSummary({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final empty = session.prayed == 0 && session.skipped == 0;
    final failed = empty && session.error != null;
    final title = failed
        ? context.tr('No se pudo cargar')
        : empty
        ? context.tr('No hay peticiones pendientes')
        : session.prayed == 1
            ? context.tr('Oraste por 1 petición')
            : '${context.tr('Oraste por')} ${session.prayed} ${context.tr('peticiones')}';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 48),
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: cs.primaryContainer,
                    child: Icon(Icons.check, size: 40, color: cs.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(title, textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    failed
                        ? session.error!
                        : empty
                        ? context.tr('Ya oraste por todas las peticiones de tu iglesia. ¡Gracias!')
                        : context.tr('Cada autor recibirá un aviso de que alguien está orando por él.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant),
                  ),
                  if (!empty) ...[
                    const SizedBox(height: 24),
                    Row(children: [
                      PrayNowStat(value: session.prayed, label: context.tr('oraciones')),
                      const SizedBox(width: 10),
                      PrayNowStat(value: session.urgentPrayed, label: context.tr('urgentes')),
                      const SizedBox(width: 10),
                      PrayNowStat(value: session.skipped, label: context.tr('saltadas')),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(context.tr('Volver al muro')),
          ),
          if (session.skipped > 0) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: session.restartWithSkipped,
              child: Text(context.tr('Orar por las saltadas')),
            ),
          ],
        ],
      ),
    );
  }
}

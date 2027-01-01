import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/member_purchase.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/event_store/store_format.dart';
import 'my_purchases_shell_screen.dart';

/// The items are set aside: the code to show when picking them up.
class EventOrderDoneScreen extends StatelessWidget {
  final MemberPurchase purchase;
  const EventOrderDoneScreen({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = TextStyle(color: cs.onSurfaceVariant);
    final until = purchase.pickupUntil;
    final next = purchase.isShipping
        ? context.tr('La iglesia te avisará cuando lo envíe.')
        : until == null
            ? context.tr('Muestra este código al recogerlos.')
            : context.tr('Muestra este código al recogerlos, a más tardar el {fecha}.').replaceAll('{fecha}', StoreFormat.day(context, until));
    final place = [?purchase.deliveryName, ?purchase.deliveryAddress].join(', ');

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ChallengeReadable(
            maxWidth: 480,
            child: Column(spacing: 20, children: [
              CircleAvatar(radius: 36, backgroundColor: cs.primaryContainer, child: Icon(Icons.check, size: 36, color: cs.primary)),
              Text(
                context.tr('Quedaron apartados'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(next, textAlign: TextAlign.center, style: muted),
              SelectableText(
                purchase.code ?? '',
                style: theme.textTheme.headlineLarge!.copyWith(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              Text(
                [place, ?purchase.deliveryInstructions].join('\n'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                context.tr('Pagas {valor} al recibirlos').replaceAll('{valor}', StoreFormat.money(purchase.total)),
                style: muted,
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute(builder: (_) => const MyPurchasesShellScreen()),
                  ),
                  child: Text(context.tr('Ver mis apartados')),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

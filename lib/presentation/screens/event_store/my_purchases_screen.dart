import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/member_purchase.dart';
import '../../providers/member_purchases_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/event_store/purchase_card.dart';

/// Everything the member set aside or bought, what is pending first.
class MyPurchasesScreen extends StatelessWidget {
  final int memberId;
  const MyPurchasesScreen({super.key, required this.memberId});

  static const _groups = {
    'Por recibir o pagar': {PurchaseStatus.reserved, PurchaseStatus.debt},
    'Entregados': {PurchaseStatus.sent, PurchaseStatus.delivered},
    'Cancelados': {PurchaseStatus.cancelled, PurchaseStatus.expired},
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MemberPurchasesProvider>();
    final purchases = provider.purchases;
    final error = provider.error;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mis apartados'))),
      body: RefreshIndicator(
        onRefresh: () => provider.load(memberId),
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
          ChallengeReadable(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (purchases == null && error == null) const LinearProgressIndicator(),
              if (error != null) ...[
                Text(context.tr(error), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(onPressed: () => provider.load(memberId), child: Text(context.tr('Reintentar'))),
                ),
              ],
              if (purchases != null && purchases.isEmpty)
                Text(context.tr('Aquí verás lo que apartes o compres en los eventos.')),
              for (final MapEntry(key: title, value: statuses) in _groups.entries)
                if (provider.withStatus(statuses) case final group when group.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 12),
                    child: Text(context.tr(title), style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  for (final purchase in group)
                    Padding(padding: const EdgeInsets.only(bottom: 12), child: PurchaseCard(memberId: memberId, purchase: purchase)),
                ],
            ]),
          ),
        ]),
      ),
    );
  }
}

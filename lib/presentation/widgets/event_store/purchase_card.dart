import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/event_store/member_purchase.dart';
import 'cancel_order_button.dart';
import 'purchase_status_badge.dart';
import 'store_format.dart';

class PurchaseCard extends StatelessWidget {
  final int memberId;
  final MemberPurchase purchase;

  const PurchaseCard({super.key, required this.memberId, required this.purchase});

  String? _note(BuildContext context) => switch (purchase.status) {
        PurchaseStatus.reserved when purchase.pickupUntil != null => context
            .tr('Recoge y paga hasta el {fecha}')
            .replaceAll('{fecha}', StoreFormat.day(context, purchase.pickupUntil!)),
        PurchaseStatus.reserved => context.tr('Pendiente de envío'),
        PurchaseStatus.debt => context.tr('Has pagado {valor}').replaceAll('{valor}', StoreFormat.money(purchase.paidAmount)),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = TextStyle(color: cs.onSurfaceVariant);
    final note = _note(context);
    final isReserved = purchase.status == PurchaseStatus.reserved;
    final place = [?purchase.deliveryName, ?purchase.deliveryAddress].join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(purchase.summary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text(purchase.eventTitle, style: muted),
            ]),
          ),
          PurchaseStatusBadge(purchase: purchase),
        ]),
        Text(StoreFormat.money(purchase.total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        if (note != null) Text(note, style: muted),
        if (isReserved && place.isNotEmpty) Text([place, ?purchase.deliveryInstructions].join('\n'), style: muted),
        if (purchase.code != null) ...[
          Divider(height: 1, color: cs.outlineVariant),
          Row(children: [
            Expanded(
              child: Text.rich(TextSpan(text: '${context.tr('Código')} ', children: [
                TextSpan(text: purchase.code, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.6)),
              ])),
            ),
            if (purchase.canCancel) CancelOrderButton(memberId: memberId, orderId: purchase.orderId!),
          ]),
        ],
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/event_store/member_purchase.dart';
import 'store_format.dart';

class PurchaseStatusBadge extends StatelessWidget {
  final MemberPurchase purchase;
  const PurchaseStatusBadge({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (label, background, ink) = switch (purchase.status) {
      PurchaseStatus.reserved => (context.tr('Apartado'), cs.surfaceContainer, cs.onSurface),
      PurchaseStatus.debt => (
          context.tr('Debes {valor}').replaceAll('{valor}', StoreFormat.money(purchase.balance)),
          cs.errorContainer,
          cs.onErrorContainer,
        ),
      PurchaseStatus.sent => (context.tr('Enviado'), cs.primaryContainer, cs.primary),
      PurchaseStatus.delivered => (context.tr('Pagado'), cs.primaryContainer, cs.primary),
      PurchaseStatus.cancelled => (context.tr('Cancelado'), cs.surfaceContainer, cs.onSurfaceVariant),
      PurchaseStatus.expired => (context.tr('Venció'), cs.surfaceContainer, cs.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull)),
      child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ink)),
    );
  }
}

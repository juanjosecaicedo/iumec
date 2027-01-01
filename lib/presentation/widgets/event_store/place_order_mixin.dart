import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/delivery_method.dart';
import '../../../domain/entities/event_store/new_event_order.dart';
import '../../providers/event_store_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/document_lookup_screen.dart';
import '../../screens/event_store/event_order_done_screen.dart';
import 'event_store_routes.dart';

/// Checks the form, asks who the member is if needed and sets the items aside.
mixin PlaceOrderMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  final address = TextEditingController();
  late final phone = TextEditingController(text: sl<MemberSessionProvider>().profile?.phone);
  final notes = TextEditingController();

  @override
  void dispose() {
    address.dispose();
    phone.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> placeOrder(EventStoreProvider provider, DeliveryMethod method) async {
    if (!formKey.currentState!.validate()) return;
    final session = sl<MemberSessionProvider>();
    if (!session.isIdentified) await _identify(session);
    if (!mounted || !session.isIdentified) return;

    String? whenShipping(TextEditingController field) =>
        method.isShipping && field.text.trim().isNotEmpty ? field.text.trim() : null;
    try {
      final purchase = await provider.order(
        session.profile!.id,
        NewEventOrder(
          storeId: provider.store!.id,
          deliveryMethodId: method.id,
          lines: provider.cart,
          address: whenShipping(address),
          phone: whenShipping(phone),
          notes: whenShipping(notes),
        ),
      );
      if (!mounted) return;
      // Back from the confirmation goes to the event, not to an empty order.
      await Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute(builder: (_) => EventOrderDoneScreen(purchase: purchase)),
        (route) => route.settings.name != eventStoreRoute,
      );
    } on Failure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(failure.message))));
    }
  }

  Future<void> _identify(MemberSessionProvider session) => Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (lookup) => DocumentLookupScreen(
          session: session,
          title: lookup.tr('Apartar'),
          subtitle: lookup.tr('Ingresa tu número de documento para saber a nombre de quién quedan los artículos.'),
          onIdentified: () => Navigator.of(lookup).pop(),
        ),
      ));
}

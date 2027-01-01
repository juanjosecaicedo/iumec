import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_purchases_provider.dart';

/// Asks first, then gives the items back.
class CancelOrderButton extends StatelessWidget {
  final int memberId;
  final int orderId;

  const CancelOrderButton({super.key, required this.memberId, required this.orderId});

  Future<void> _cancel(BuildContext context) async {
    final provider = context.read<MemberPurchasesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.tr('¿Cancelar este apartado?')),
        content: Text(dialog.tr('Los artículos quedan libres para otra persona.')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(dialog.tr('No, conservarlo'))),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(dialog).colorScheme.error),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(dialog.tr('Sí, cancelar')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await provider.cancel(memberId, orderId);
      messenger.showSnackBar(SnackBar(content: Text(strings.t('Apartado cancelado'))));
    } on Failure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(strings.t(failure.message))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
      onPressed: () => _cancel(context),
      child: Text(context.tr('Cancelar')),
    );
  }
}

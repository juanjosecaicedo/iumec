import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kid_pickup_people_provider.dart';
import '../../providers/kids_checkin_provider.dart';
import '../../screens/kids/kid_pickup_people_screen.dart';
import '../../screens/kids/kids_precheckin_screen.dart';

/// Pre-check-in and the list of people allowed to pick up the children.
class KidsActionsRow extends StatelessWidget {
  final int memberId;
  final bool hasPass;
  const KidsActionsRow({super.key, required this.memberId, required this.hasPass});

  void _open(BuildContext context, Widget screen) {
    final kids = context.read<KidsCheckinProvider>();
    final people = context.read<KidPickupPeopleProvider>();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MultiProvider(
        providers: [ChangeNotifierProvider.value(value: kids), ChangeNotifierProvider.value(value: people)],
        child: screen,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KidsCheckinProvider>();
    final canPrecheck = provider.services.allowPrecheckin &&
        provider.services.services.isNotEmpty &&
        (provider.family?.children.isNotEmpty ?? false);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canPrecheck)
          FilledButton.icon(
            onPressed: () => _open(context, KidsPrecheckinScreen(memberId: memberId)),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            icon: const Icon(Icons.qr_code_2_outlined),
            label: Text(context.tr(hasPass ? 'Agregar otro niño al check-in' : 'Pre-check-in')),
          ),
        OutlinedButton.icon(
          onPressed: () => _open(context, KidPickupPeopleScreen(memberId: memberId)),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          icon: const Icon(Icons.verified_user_outlined),
          label: Text(context.tr('Personas autorizadas')),
        ),
      ],
    );
  }
}

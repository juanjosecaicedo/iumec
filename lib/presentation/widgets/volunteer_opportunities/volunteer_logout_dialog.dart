import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';
import '../../providers/volunteer_opportunities_provider.dart';

import '../../../core/l10n/app_strings.dart';
Future<void> confirmVolunteerLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(context.tr('Cambiar identificación')),
      content: Text(context.tr('¿Deseas salir y buscar otro número de documento?')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.tr('Salir')),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    context.read<VolunteerOpportunitiesProvider>().reset();
    context.read<MyVolunteerEnrollmentsProvider>().reset();
    context.read<MemberSessionProvider>().clearSession();
  }
}

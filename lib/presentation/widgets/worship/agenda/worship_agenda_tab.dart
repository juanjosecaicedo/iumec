import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../providers/worship_agenda_provider.dart';
import 'worship_agenda_view.dart';

/// "Agenda" tab of the worship ministry: my invitations and services.
class WorshipAgendaTab extends StatelessWidget {
  const WorshipAgendaTab({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: sl<WorshipAgendaProvider>(),
    child: const WorshipAgendaView(),
  );
}

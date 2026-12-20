import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kids_checkin_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/kids/kid_alert_card.dart';
import '../../widgets/kids/kid_children_section.dart';
import '../../widgets/kids/kid_pass_card.dart';
import '../../widgets/kids/kids_actions_row.dart';
import 'add_kid_screen.dart';

/// "My children": today's pass (code + QR), the teachers' calls and the family's kids.
class KidsScreen extends StatefulWidget {
  final int memberId;
  const KidsScreen({super.key, required this.memberId});

  @override
  State<KidsScreen> createState() => _KidsScreenState();
}

class _KidsScreenState extends State<KidsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<KidsCheckinProvider>().load(widget.memberId));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KidsCheckinProvider>();
    final pass = provider.activePass;
    final alert = pass?.waitingAlert;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mis niños'))),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'kids_add_fab',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(value: provider, child: AddKidScreen(memberId: widget.memberId)),
        )),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text(context.tr('Agregar niño')),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.load(widget.memberId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            ChallengeReadable(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (provider.loading && provider.family == null) const LinearProgressIndicator(),
                  if (provider.error != null) Text(provider.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  if (alert != null) KidAlertCard(alert: alert, memberId: widget.memberId),
                  if (pass != null) KidPassCard(pass: pass),
                  KidsActionsRow(memberId: widget.memberId, hasPass: pass != null),
                  const SizedBox(height: 16),
                  KidChildrenSection(memberId: widget.memberId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

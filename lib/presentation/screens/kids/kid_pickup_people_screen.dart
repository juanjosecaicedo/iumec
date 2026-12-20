import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kid_pickup_people_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/kids/kid_pickup_person_tile.dart';
import 'add_kid_pickup_person_screen.dart';

/// Who may pick up the children. The teacher compares faces with these photos.
class KidPickupPeopleScreen extends StatefulWidget {
  final int memberId;
  const KidPickupPeopleScreen({super.key, required this.memberId});

  @override
  State<KidPickupPeopleScreen> createState() => _KidPickupPeopleScreenState();
}

class _KidPickupPeopleScreenState extends State<KidPickupPeopleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<KidPickupPeopleProvider>().load(widget.memberId));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KidPickupPeopleProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Personas autorizadas'))),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'kid_pickup_add_fab',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: AddKidPickupPersonScreen(memberId: widget.memberId),
          ),
        )),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(context.tr('Agregar persona')),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.load(widget.memberId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            ChallengeReadable(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                  context.tr('Solo estas personas pueden recoger a tus hijos. Sube una foto clara de su cara.'),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                if (provider.loading && provider.people.isEmpty) const LinearProgressIndicator(),
                if (provider.error != null) Text(provider.error!, style: TextStyle(color: scheme.error)),
                for (final person in provider.people) KidPickupPersonTile(person: person, memberId: widget.memberId),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

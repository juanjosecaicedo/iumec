import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../data/sources/remote/kids_checkin_remote_data_source.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';
import '../../providers/kid_pickup_people_provider.dart';

/// The private photo, fetched with the app's API key; initials when there is none.
class KidPersonPhoto extends StatelessWidget {
  final KidPickupPerson person;
  final int memberId;
  final double size;
  const KidPersonPhoto({super.key, required this.person, required this.memberId, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = Text(person.name.isEmpty ? '?' : person.name[0], style: TextStyle(color: scheme.onSurface));
    if (!person.hasPhoto) {
      return CircleAvatar(radius: size / 2, backgroundColor: scheme.surfaceContainer, child: initials);
    }
    final uri = context.read<KidPickupPeopleProvider>().photoUri(memberId, person.id);
    return ClipOval(
      child: Image.network(webHtmlElementStrategy: WebHtmlElementStrategy.fallback, 
        uri.toString(),
        headers: KidsCheckinRemoteDataSource.photoHeaders,
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: person.name,
        errorBuilder: (_, _, _) => CircleAvatar(radius: size / 2, backgroundColor: scheme.surfaceContainer, child: initials),
      ),
    );
  }
}

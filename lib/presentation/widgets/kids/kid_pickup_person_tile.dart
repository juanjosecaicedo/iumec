import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';
import '../../providers/kid_pickup_people_provider.dart';
import 'kid_person_photo.dart';
import 'kid_photo_picker.dart';
import 'kids_error_text.dart';

class KidPickupPersonTile extends StatelessWidget {
  final KidPickupPerson person;
  final int memberId;
  const KidPickupPersonTile({super.key, required this.person, required this.memberId});

  Future<void> _changePhoto(BuildContext context) async {
    final provider = context.read<KidPickupPeopleProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final photo = await pickKidPhoto(context);
    if (photo == null || !context.mounted) return;
    try {
      await provider.updatePhoto(memberId, person.id, photo);
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    }
  }

  Future<void> _remove(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<KidPickupPeopleProvider>().remove(memberId, person.id);
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final role = person.isGuardian ? context.tr('Acudiente') : (person.relationship ?? context.tr('Autorizado'));

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minVerticalPadding: 12,
        leading: KidPersonPhoto(person: person, memberId: memberId),
        title: Text(person.name),
        subtitle: Text(person.hasPhoto ? role : '$role · ${context.tr('Falta la foto')}',
            style: TextStyle(color: person.hasPhoto ? scheme.onSurfaceVariant : scheme.error)),
        trailing: PopupMenuButton<String>(
          tooltip: context.tr('Opciones'),
          onSelected: (value) => value == 'photo' ? _changePhoto(context) : _remove(context),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'photo', child: Text(context.tr(person.hasPhoto ? 'Cambiar foto' : 'Subir foto'))),
            if (!person.isGuardian) PopupMenuItem(value: 'remove', child: Text(context.tr('Quitar de la lista'))),
          ],
        ),
      ),
    );
  }
}

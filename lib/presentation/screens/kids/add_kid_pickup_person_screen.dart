import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';
import '../../providers/kid_pickup_people_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/kids/kid_photo_picker.dart';
import '../../widgets/kids/kid_pickup_person_fields.dart';
import '../../widgets/kids/kids_error_text.dart';

/// A grandparent, aunt or driver allowed to pick up the children, with a photo of their face.
class AddKidPickupPersonScreen extends StatefulWidget {
  final int memberId;
  const AddKidPickupPersonScreen({super.key, required this.memberId});

  @override
  State<AddKidPickupPersonScreen> createState() => _AddKidPickupPersonScreenState();
}

class _AddKidPickupPersonScreenState extends State<AddKidPickupPersonScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = KidPickupPersonControllers();
  String? _photo;
  bool _saving = false;
  bool _photoMissing = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _photoMissing = _photo == null);
    if (!_form.currentState!.validate() || _photo == null) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<KidPickupPeopleProvider>().add(widget.memberId, _fields.toPerson(_photo!));
      navigator.pop();
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Agregar persona autorizada'))),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          ChallengeReadable(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () async {
                    final path = await pickKidPhoto(context);
                    if (path != null) setState(() => _photo = path);
                  },
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: scheme.surfaceContainer,
                    backgroundImage: _photo == null ? null : FileImage(File(_photo!)),
                    child: _photo == null ? Icon(Icons.add_a_photo_outlined, color: scheme.onSurfaceVariant) : null,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr(_photoMissing ? 'La foto es obligatoria' : 'Una foto clara de la cara'),
                textAlign: TextAlign.center,
                style: TextStyle(color: _photoMissing ? scheme.error : scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              KidPickupPersonFields(controllers: _fields),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: Text(context.tr('Guardar')),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

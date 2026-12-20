import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kids_checkin_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/kids/kid_form_fields.dart';
import '../../widgets/kids/kids_error_text.dart';

/// Adds a child to the family so they can be checked in.
class AddKidScreen extends StatefulWidget {
  final int memberId;
  const AddKidScreen({super.key, required this.memberId});

  @override
  State<AddKidScreen> createState() => _AddKidScreenState();
}

class _AddKidScreenState extends State<AddKidScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = KidFormControllers();
  bool _saving = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = context.tr('Niño agregado a tu familia');
    try {
      await context.read<KidsCheckinProvider>().addKid(widget.memberId, _fields.toKid());
      messenger.showSnackBar(SnackBar(content: Text(added)));
      navigator.pop();
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Agregar niño'))),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          ChallengeReadable(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              KidFormFields(controllers: _fields),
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

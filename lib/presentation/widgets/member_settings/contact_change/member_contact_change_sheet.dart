import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/member_contact_field.dart';
import '../../../providers/member_settings_provider.dart';
import '../member_profile_form_controller.dart';
import 'member_contact_change_texts.dart';
import 'member_contact_change_step.dart';

/// Changes the email or phone in two steps: the new value, then the code.
class MemberContactChangeSheet extends StatefulWidget {
  final MemberContactField field;
  const MemberContactChangeSheet({super.key, required this.field});

  @override
  State<MemberContactChangeSheet> createState() => _SheetState();
}

class _SheetState extends State<MemberContactChangeSheet> {
  final _value = TextEditingController();
  final _code = TextEditingController();
  String? _changeId;

  @override
  void dispose() {
    _value.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send(MemberSettingsProvider p) async {
    if (_value.text.trim().isEmpty) return;
    final id = await p.requestContactChange(
      memberId: p.profile!.id,
      field: widget.field,
      value: _value.text,
    );
    if (id != null && mounted) setState(() => _changeId = id);
  }

  Future<void> _confirm(MemberSettingsProvider p) async {
    if (_code.text.trim().length != 6) return;
    final ok = await p.confirmContactChange(
      memberId: p.profile!.id,
      changeId: _changeId!,
      code: _code.text,
    );
    if (!ok || !mounted) return;
    await MemberProfileFormController.syncSession(context, p);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final done = context.tr('Tus datos de contacto se actualizaron.');
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    final t = MemberContactChangeTexts(context, widget.field);
    final busy = p.submitting;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + insets),
      child: _changeId == null
          ? MemberContactChangeStep(
              title: t.title,
              message: t.valueMessage,
              controller: _value,
              fieldLabel: t.valueLabel,
              keyboardType: t.keyboardType,
              actionLabel: context.tr('Enviar código'),
              onAction: busy ? null : () => _send(p),
              error: p.actionError,
            )
          : MemberContactChangeStep(
              title: t.title,
              message: t.codeMessage,
              controller: _code,
              fieldLabel: context.tr('Código de 6 dígitos'),
              keyboardType: TextInputType.number,
              isCode: true,
              actionLabel: context.tr('Confirmar'),
              onAction: busy ? null : () => _confirm(p),
              error: p.actionError,
              footer: TextButton(
                onPressed: busy ? null : () => _send(p),
                child: Text(context.tr('Reenviar código')),
              ),
            ),
    );
  }
}

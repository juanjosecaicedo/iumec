import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_settings_provider.dart';
import 'member_profile_form_controller.dart';

/// "Guardar cambios": pinned at the bottom on phones ([pinned]), at the end of
/// the form on wide screens.
class MemberSaveButton extends StatelessWidget {
  final MemberProfileFormController form;
  final bool pinned;

  const MemberSaveButton({super.key, required this.form, this.pinned = false});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    final button = FilledButton(
      key: const ValueKey('profile_save_btn'),
      style: FilledButton.styleFrom(
        minimumSize: Size(pinned ? double.infinity : 200, 48),
      ),
      onPressed: p.submitting ? null : () => form.save(context, p),
      child: p.submitting
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(context.tr('Guardar cambios')),
    );
    if (!pinned) {
      return Align(alignment: Alignment.centerRight, child: button);
    }
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: button,
      ),
    );
  }
}

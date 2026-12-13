import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/member_settings.dart';
import '../providers/member_settings_provider.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/member_settings/church_change/church_change_bottom_bar.dart';
import '../widgets/member_settings/church_change/church_change_confirm_sheet.dart';
import '../widgets/member_settings/church_change/church_change_intro.dart';
import '../widgets/member_settings/member_profile_form_controller.dart';
import '../widgets/registration/registration_church_picker.dart';

/// Lets a member pick the church they now attend.
class ChangeChurchScreen extends StatefulWidget {
  final MemberFullProfile profile;
  const ChangeChurchScreen({super.key, required this.profile});

  static Future<void> open(BuildContext context, MemberFullProfile profile) {
    final provider = sl<MemberSettingsProvider>()..clearActionError();
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: ChangeChurchScreen(profile: profile),
      ),
    ));
  }

  @override
  State<ChangeChurchScreen> createState() => _ChangeChurchScreenState();
}

class _ChangeChurchScreenState extends State<ChangeChurchScreen> {
  Church? _selected;

  String? get _currentId => widget.profile.churchId?.toString();

  bool get _changed => _selected != null && _selected!.id != _currentId;

  Future<void> _continue(MemberSettingsProvider p) async {
    final church = _selected!;
    final confirmed = await ChurchChangeConfirmSheet.show(
        context, from: widget.profile.churchName, to: church.name);
    if (confirmed != true || !mounted) return;
    final churchId = int.tryParse(church.id);
    if (churchId == null) return;
    final ok =
        await p.changeChurch(memberId: widget.profile.id, churchId: churchId);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final message = ok
        ? context.tr('Ahora perteneces a {church}.').replaceAll('{church}', church.name)
        : (p.actionError ?? context.tr('No se pudo guardar los cambios.'));
    if (ok) {
      await MemberProfileFormController.syncSession(context, p);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Cambiar de iglesia'))),
      body: ChallengeReadable(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const ChurchChangeIntro(),
                  const SizedBox(height: 16),
                  RegistrationChurchPicker(
                    selectedId: _selected?.id ?? _currentId,
                    onSelected: (c) => setState(() => _selected = c),
                  ),
                ],
              ),
            ),
            ChurchChangeBottomBar(
              busy: p.submitting,
              onContinue: _changed && !p.submitting ? () => _continue(p) : null,
            ),
          ],
        ),
      ),
    );
  }
}

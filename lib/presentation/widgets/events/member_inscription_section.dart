import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/document_lookup_screen.dart';

/// "I am a member" tab of an event registration: only a signed-in member can
/// register as themselves.
class MemberInscriptionSection extends StatefulWidget {
  final MemberSessionProvider session;
  final String confirmLabel;
  final bool isRegistering;
  final ValueChanged<int> onConfirm;

  const MemberInscriptionSection({
    super.key,
    required this.session,
    required this.confirmLabel,
    required this.isRegistering,
    required this.onConfirm,
  });

  @override
  State<MemberInscriptionSection> createState() =>
      _MemberInscriptionSectionState();
}

class _MemberInscriptionSectionState extends State<MemberInscriptionSection> {
  @override
  void initState() {
    super.initState();
    widget.session.init();
  }

  Future<void> _signIn() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (signInContext) => DocumentLookupScreen(
          session: widget.session,
          title: signInContext.tr('Inscripción al Evento'),
          subtitle: signInContext.tr(
            'Ingresa tu número de documento para inscribirte como miembro.',
          ),
          onIdentified: () => Navigator.of(signInContext).pop(),
        ),
      ),
    );
    // Leaving the screen without finishing abandons the attempt.
    if (!widget.session.isIdentified) widget.session.cancelCode();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final profile = widget.session.profile;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: profile == null
              ? [
                  Text(
                    context.tr('Inicia sesión para inscribirte como miembro.'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const ValueKey('inscription_member_sign_in'),
                    onPressed: _signIn,
                    child: Text(context.tr('Iniciar sesión')),
                  ),
                ]
              : [
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: LuminaFaithDesignSystem.textPrimary,
                      child: Icon(Icons.check, color: Colors.white),
                    ),
                    title: Text(profile.fullName),
                    subtitle:
                        profile.email == null ? null : Text(profile.email!),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const ValueKey('inscription_member_confirm'),
                      onPressed: widget.isRegistering
                          ? null
                          : () => widget.onConfirm(profile.id),
                      child: widget.isRegistering
                          ? const CircularProgressIndicator()
                          : Text(
                              widget.confirmLabel,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
        );
      },
    );
  }
}

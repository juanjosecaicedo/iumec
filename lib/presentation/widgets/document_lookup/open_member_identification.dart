import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/document_lookup_screen.dart';

/// Opens "identify with your ID" as its own screen and closes it once the
/// member is identified. Leaving without finishing abandons the attempt.
Future<void> openMemberIdentification(BuildContext context, MemberSessionProvider session) async {
  // Already signed in: there is nothing to identify.
  if (session.isIdentified) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (lookupContext) => DocumentLookupScreen(
        session: session,
        title: lookupContext.tr('Identifícate'),
        subtitle: lookupContext.tr(
          'Ingresa tu número de documento para jugar los retos, la sopa bíblica y ver tu asistencia y tus citas.',
        ),
        onIdentified: () => Navigator.of(lookupContext).pop(),
      ),
    ),
  );
  if (!session.isIdentified) session.cancelCode();
}

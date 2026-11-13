import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_event_registrations_provider.dart';
import '../../screens/document_lookup_screen.dart';
import '../../screens/events/my_event_registrations_screen.dart';

import '../../../core/l10n/app_strings.dart';
class MyEventRegistrationsTabShell extends StatefulWidget {
  final MemberSessionProvider? sessionProvider;

  const MyEventRegistrationsTabShell({super.key, this.sessionProvider});

  @override
  State<MyEventRegistrationsTabShell> createState() =>
      _MyEventRegistrationsTabShellState();
}

class _MyEventRegistrationsTabShellState
    extends State<MyEventRegistrationsTabShell> {
  late final MemberSessionProvider _session;

  @override
  void initState() {
    super.initState();
    _session =
        widget.sessionProvider ??
        _tryGetSession() ??
        sl<MemberSessionProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _session.init();
    });
  }

  MemberSessionProvider? _tryGetSession() {
    try {
      return context.read<MemberSessionProvider>();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _session,
      child: Consumer<MemberSessionProvider>(
        builder: (context, session, _) {
          if (!session.initialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!session.isIdentified) {
            return DocumentLookupScreen(
              session: session,
              title: context.tr('Mis Inscripciones'),
              subtitle: context.tr(
                'Ingresa tu número de documento para consultar tus inscripciones a los eventos de la iglesia.',
              ),
            );
          }

          return ChangeNotifierProvider(
            create: (_) => sl<MyEventRegistrationsProvider>(),
            child: MyEventRegistrationsScreen(
              documentNumber: session.profile!.documentNumber,
            ),
          );
        },
      ),
    );
  }
}

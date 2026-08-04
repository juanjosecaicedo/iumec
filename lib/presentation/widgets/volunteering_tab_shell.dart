import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/volunteering_config_provider.dart';
import '../screens/document_lookup_screen.dart';
import '../screens/volunteer_opportunities_screen.dart';

class VolunteeringTabShell extends StatefulWidget {
  const VolunteeringTabShell({super.key});

  @override
  State<VolunteeringTabShell> createState() => _VolunteeringTabShellState();
}

class _VolunteeringTabShellState extends State<VolunteeringTabShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberSessionProvider>().init();
      context.read<VolunteeringConfigProvider>().ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    final configProvider = context.watch<VolunteeringConfigProvider>();

    if (!session.initialized || configProvider.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (configProvider.config?.enabled != true) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.volunteer_activism_outlined,
                  size: 48,
                  color: LuminaFaithDesignSystem.secondary,
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                Text(
                  'El voluntariado no está disponible en este momento.',
                  textAlign: TextAlign.center,
                  style: LuminaFaithDesignSystem.bodyMd,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!session.isIdentified) {
      return DocumentLookupScreen(
        session: session,
        title: 'Voluntariado',
        subtitle:
            'Ingresa tu número de documento para ver o gestionar tus '
            'vinculaciones de voluntariado.',
      );
    }

    return const VolunteerOpportunitiesScreen();
  }
}

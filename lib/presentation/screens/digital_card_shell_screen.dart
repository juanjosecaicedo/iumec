import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/digital_card_provider.dart';
import '../providers/member_session_provider.dart';
import 'digital_card_screen.dart';
import 'document_lookup_screen.dart';

class DigitalCardShellScreen extends StatefulWidget {
  const DigitalCardShellScreen({super.key});

  @override
  State<DigitalCardShellScreen> createState() => _DigitalCardShellScreenState();
}

class _DigitalCardShellScreenState extends State<DigitalCardShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!session.isIdentified) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Carnet Digital'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Carnet Digital'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver tu carnet digital con QR.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<DigitalCardProvider>(),
      child: const DigitalCardScreen(),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/offerings_provider.dart';
import 'document_lookup_screen.dart';
import 'offerings_screen.dart';

class OfferingsShellScreen extends StatefulWidget {
  const OfferingsShellScreen({super.key});

  @override
  State<OfferingsShellScreen> createState() => _OfferingsShellScreenState();
}

class _OfferingsShellScreenState extends State<OfferingsShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Diezmos y Ofrendas'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Diezmos y Ofrendas'),
          subtitle: context.tr(
            'Ingresa tu número de documento para diezmar, ofrendar o solicitar tu certificado.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<OfferingsProvider>(),
      child: const OfferingsScreen(),
    );
  }
}

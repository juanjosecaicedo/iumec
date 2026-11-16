import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/testimonies_provider.dart';
import 'document_lookup_screen.dart';
import 'testimonies_screen.dart';

class TestimoniesShellScreen extends StatefulWidget {
  const TestimoniesShellScreen({super.key});

  @override
  State<TestimoniesShellScreen> createState() => _TestimoniesShellScreenState();
}

class _TestimoniesShellScreenState extends State<TestimoniesShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Testimonios'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Testimonios'),
          subtitle: context.tr(
            'Ingresa tu número de documento para leer y compartir testimonios.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<TestimoniesProvider>(),
      child: const TestimoniesScreen(),
    );
  }
}

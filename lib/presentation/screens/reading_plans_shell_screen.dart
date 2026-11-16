import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/reading_plans_provider.dart';
import 'document_lookup_screen.dart';
import 'reading_plans_screen.dart';

class ReadingPlansShellScreen extends StatefulWidget {
  const ReadingPlansShellScreen({super.key});

  @override
  State<ReadingPlansShellScreen> createState() =>
      _ReadingPlansShellScreenState();
}

class _ReadingPlansShellScreenState extends State<ReadingPlansShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Lectura Bíblica'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Lectura Bíblica'),
          subtitle: context.tr(
            'Ingresa tu número de documento para seguir planes de lectura y devocionales.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<ReadingPlansProvider>(),
      child: const ReadingPlansScreen(),
    );
  }
}

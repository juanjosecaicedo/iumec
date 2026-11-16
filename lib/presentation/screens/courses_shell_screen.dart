import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/courses_provider.dart';
import '../providers/member_session_provider.dart';
import 'courses_screen.dart';
import 'document_lookup_screen.dart';

class CoursesShellScreen extends StatefulWidget {
  const CoursesShellScreen({super.key});

  @override
  State<CoursesShellScreen> createState() => _CoursesShellScreenState();
}

class _CoursesShellScreenState extends State<CoursesShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Escuela Bíblica'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Escuela Bíblica'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver los cursos y tu progreso.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<CoursesProvider>(),
      child: const CoursesScreen(),
    );
  }
}

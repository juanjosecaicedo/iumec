import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../widgets/courses/course_catalog_tab.dart';
import '../widgets/courses/my_courses_tab.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Escuela Bíblica')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Catálogo')),
              Tab(text: context.tr('Mis Cursos')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            CourseCatalogTab(memberId: memberId),
            MyCoursesTab(memberId: memberId),
          ],
        ),
      ),
    );
  }
}

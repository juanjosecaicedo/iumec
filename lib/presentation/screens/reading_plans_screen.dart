import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../widgets/reading_plans/reading_plans_list_tab.dart';

class ReadingPlansScreen extends StatelessWidget {
  const ReadingPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Lectura Bíblica')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Explorar')),
              Tab(text: context.tr('Mis Planes')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ReadingPlansListTab(memberId: memberId, mine: false),
            ReadingPlansListTab(memberId: memberId, mine: true),
          ],
        ),
      ),
    );
  }
}

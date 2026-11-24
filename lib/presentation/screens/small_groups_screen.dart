import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../widgets/small_groups/small_groups_list_tab.dart';

class SmallGroupsScreen extends StatelessWidget {
  const SmallGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Células')),
          bottom: TabBar(
            labelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: [
              Tab(text: context.tr('Explorar')),
              Tab(text: context.tr('Mis Células')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SmallGroupsListTab(memberId: memberId, mine: false),
            SmallGroupsListTab(memberId: memberId, mine: true),
          ],
        ),
      ),
    );
  }
}

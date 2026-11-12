import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_volunteer_enrollments_provider.dart';
import '../providers/volunteer_opportunities_provider.dart';
import '../widgets/volunteer_opportunities/my_enrollments_tab.dart';
import '../widgets/volunteer_opportunities/opportunities_tab.dart';
import '../widgets/volunteer_opportunities/volunteer_logout_dialog.dart';

class VolunteerOpportunitiesScreen extends StatefulWidget {
  const VolunteerOpportunitiesScreen({super.key});

  @override
  State<VolunteerOpportunitiesScreen> createState() =>
      _VolunteerOpportunitiesScreenState();
}

class _VolunteerOpportunitiesScreenState
    extends State<VolunteerOpportunitiesScreen> {
  int _memberId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<VolunteerOpportunitiesProvider>().loadFirst(_memberId);
      context.read<MyVolunteerEnrollmentsProvider>().loadFirst(_memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<MemberSessionProvider>().profile;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Voluntariado',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (profile != null)
                Text(
                  profile.fullName,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_outlined),
              tooltip: 'Cambiar identificación',
              onPressed: () => confirmVolunteerLogout(context),
            ),
          ],
          bottom: const TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            unselectedLabelColor: LuminaFaithDesignSystem.secondary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: 'Oportunidades'),
              Tab(text: 'Mis vinculaciones'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            OpportunitiesTab(memberIdOf: () => _memberId),
            MyEnrollmentsTab(memberIdOf: () => _memberId),
          ],
        ),
      ),
    );
  }
}

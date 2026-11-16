import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/attendance.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_attendances_provider.dart';
import '../widgets/attendance_card.dart';
import '../widgets/attendance_summary_card.dart';
import '../widgets/member_list/member_list_empty_view.dart';
import '../widgets/member_list/member_list_navigation.dart';
import '../widgets/member_list/member_list_scaffold.dart';
import '../widgets/member_list/member_logout_dialog.dart';
import '../widgets/member_list/member_paginated_list_view.dart';

import '../../core/l10n/app_strings.dart';
class MyAttendancesScreen extends StatefulWidget {
  const MyAttendancesScreen({super.key});

  @override
  State<MyAttendancesScreen> createState() => _MyAttendancesScreenState();
}

class _MyAttendancesScreenState extends State<MyAttendancesScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<MyAttendancesProvider>().loadMore(_memberId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<MyAttendancesProvider>().loadFirst(_memberId),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int get _memberId => context.read<MemberSessionProvider>().profile!.id;

  Future<void> _logout() async {
    if (await showMemberLogoutDialog(context) == true && mounted) {
      context.read<MyAttendancesProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<MemberSessionProvider>().profile;
    final list = context.watch<MyAttendancesProvider>();

    return MemberListScaffold(
      title: context.tr('Mi Asistencia'),
      subtitle: profile?.fullName,
      fabHeroTag: 'my_attendances_fab',
      onLogout: _logout,
      onAdd: () => openNewAttendanceScreen(context, memberId: _memberId),
      body: Column(
        children: [
          if (list.summary != null)
            AttendanceSummaryCard(summary: list.summary!),
          Expanded(
            child: MemberPaginatedListView<Attendance>(
              loading: list.loading,
              error: list.error,
              items: list.items,
              isEmpty: list.isEmpty,
              hasMore: list.hasMore,
              scrollController: _scrollController,
              onRefresh: () =>
                  context.read<MyAttendancesProvider>().refresh(_memberId),
              emptyView: MemberListEmptyView(
                icon: Icons.event_available_outlined,
                title: context.tr('Aún no tienes asistencias'),
                subtitle: context.tr(
                    'Registra tu asistencia a un evento o servicio con el botón +'),
                buttonLabel: 'Registrar mi asistencia',
                onAction: () =>
                    openNewAttendanceScreen(context, memberId: _memberId),
              ),
              itemBuilder: (_, a) => AttendanceCard(
                attendance: a,
                onTap: () => openAttendanceDetailScreen(
                  context,
                  attendanceId: a.id,
                  memberId: _memberId,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

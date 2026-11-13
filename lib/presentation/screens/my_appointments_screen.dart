import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/appointment.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_appointments_provider.dart';
import '../widgets/appointment_card.dart';
import '../widgets/member_list/member_list_empty_view.dart';
import '../widgets/member_list/member_list_navigation.dart';
import '../widgets/member_list/member_list_scaffold.dart';
import '../widgets/member_list/member_logout_dialog.dart';
import '../widgets/member_list/member_paginated_list_view.dart';

import '../../core/l10n/app_strings.dart';
class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<MyAppointmentsProvider>().loadMore(_memberId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<MyAppointmentsProvider>().loadFirst(_memberId),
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
      context.read<MyAppointmentsProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<MemberSessionProvider>().profile;
    final list = context.watch<MyAppointmentsProvider>();

    return MemberListScaffold(
      title: context.tr('Mis Citas'),
      subtitle: profile?.fullName,
      fabHeroTag: 'my_appointments_fab',
      onLogout: _logout,
      onAdd: () => openNewAppointmentScreen(context, memberId: _memberId),
      body: MemberPaginatedListView<Appointment>(
        loading: list.loading,
        error: list.error,
        items: list.items,
        isEmpty: list.isEmpty,
        hasMore: list.hasMore,
        scrollController: _scrollController,
        onRefresh: () =>
            context.read<MyAppointmentsProvider>().refresh(_memberId),
        emptyView: MemberListEmptyView(
          icon: Icons.calendar_today_outlined,
          title: context.tr('Aún no tienes citas'),
          subtitle: context.tr('Solicita tu primera cita usando el botón +'),
          buttonLabel: 'Solicitar mi primera cita',
          onAction: () =>
              openNewAppointmentScreen(context, memberId: _memberId),
        ),
        itemBuilder: (_, a) => AppointmentCard(
          appointment: a,
          onTap: () => openAppointmentDetailScreen(
            context,
            appointmentId: a.id,
            memberId: _memberId,
          ),
        ),
      ),
    );
  }
}

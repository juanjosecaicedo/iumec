import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_appointments_provider.dart';
import '../widgets/appointments/my_appointments_body.dart';
import '../widgets/member_list/member_list_scaffold.dart';
import '../widgets/member_list/member_logout_dialog.dart';

/// The member's appointments: the next one (or a prompt to book one) and the
/// history. On wide windows the booking form sits beside the list.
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
      final p = _scrollController.position;
      if (p.pixels >= p.maxScrollExtent - 200) {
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
    return MemberListScaffold(
      title: context.tr('Mis citas'),
      subtitle: profile?.fullName,
      fabHeroTag: 'my_appointments_fab',
      onLogout: _logout,
      body: MyAppointmentsBody(
        memberId: _memberId,
        scrollController: _scrollController,
      ),
    );
  }
}

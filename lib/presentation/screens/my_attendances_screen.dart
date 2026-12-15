import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../domain/entities/attendance_month.dart';
import '../providers/attendance_calendar_provider.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_attendances_provider.dart';
import '../widgets/member_list/member_list_scaffold.dart';
import '../widgets/member_list/member_logout_dialog.dart';
import '../widgets/my_attendances/my_attendances_body.dart';

/// The member's attendance: today's status, totals, and their history as a
/// month calendar (default) or a list.
class MyAttendancesScreen extends StatefulWidget {
  const MyAttendancesScreen({super.key});

  @override
  State<MyAttendancesScreen> createState() => _MyAttendancesScreenState();
}

class _MyAttendancesScreenState extends State<MyAttendancesScreen> {
  final _scrollController = ScrollController();
  final _calendar = sl<AttendanceCalendarProvider>();
  DateTime? _loadedMonth;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _calendar.addListener(_onMonthChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _calendar.removeListener(_onMonthChanged);
    _calendar.dispose();
    super.dispose();
  }

  int get _memberId => context.read<MemberSessionProvider>().profile!.id;

  Future<void> _load() async {
    _calendar.loadServices(context.read<MemberSessionProvider>().profile?.churchId);
    final list = context.read<MyAttendancesProvider>();
    await list.loadFirst(_memberId);
    if (mounted) await list.loadUntil(_memberId, _calendar.month);
  }

  // The list view loads older pages as it scrolls.
  void _onScroll() {
    final p = _scrollController.position;
    if (_calendar.view == AttendanceView.list && p.pixels >= p.maxScrollExtent - 200) {
      context.read<MyAttendancesProvider>().loadMore(_memberId);
    }
  }

  // The calendar needs every attendance of the month it shows.
  void _onMonthChanged() {
    if (_loadedMonth == _calendar.month || !mounted) return;
    _loadedMonth = _calendar.month;
    context.read<MyAttendancesProvider>().loadUntil(_memberId, _calendar.month);
  }

  Future<void> _logout() async {
    if (await showMemberLogoutDialog(context) == true && mounted) {
      context.read<MyAttendancesProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<MemberSessionProvider>().profile;
    return ChangeNotifierProvider.value(
      value: _calendar,
      child: MemberListScaffold(
        title: context.tr('Mi asistencia'),
        subtitle: profile?.fullName,
        fabHeroTag: 'my_attendances_fab',
        onLogout: _logout,
        body: MyAttendancesBody(
          memberId: _memberId,
          scrollController: _scrollController,
          onRefresh: _load,
        ),
      ),
    );
  }
}

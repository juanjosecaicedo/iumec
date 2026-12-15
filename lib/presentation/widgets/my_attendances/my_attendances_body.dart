import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance_month.dart';
import '../../providers/attendance_calendar_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'attendance_calendar_card.dart';
import 'attendance_day_panel.dart';
import 'attendance_history_list.dart';
import 'attendance_stats_row.dart';
import 'attendance_today_card.dart';
import 'attendance_view_toggle.dart';

/// Lays out "Mi asistencia": one column on phones and tablets in portrait;
/// from tablets in landscape up, the calendar (or list) beside today's
/// status, the totals and the picked day.
class MyAttendancesBody extends StatelessWidget {
  final int memberId;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;

  const MyAttendancesBody({
    super.key,
    required this.memberId,
    required this.scrollController,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isCalendar = context.select<AttendanceCalendarProvider, bool>(
      (p) => p.view == AttendanceView.calendar,
    );
    const gap = SizedBox(height: 16);

    return LayoutBuilder(builder: (context, constraints) {
      final wide = ChallengeBreakpoints.isWide(constraints.maxWidth);
      final history = isCalendar
          ? <Widget>[AttendanceCalendarCard(large: wide)]
          : <Widget>[AttendanceHistoryList(memberId: memberId)];
      final dayPanel = isCalendar ? AttendanceDayPanel(memberId: memberId) : null;

      if (!wide) {
        final margin = LuminaFaithDesignSystem.getPageMargin(context);
        return ChallengeReadable(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(margin, 16, margin, 40),
              children: [
                AttendanceTodayCard(memberId: memberId),
                gap,
                const AttendanceStatsRow(),
                gap,
                const AttendanceViewToggle(),
                gap,
                ...history,
                if (dayPanel != null) ...[gap, dayPanel],
              ],
            ),
          ),
        );
      }

      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: onRefresh,
                child: ListView(
                  controller: scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(28, 20, 12, 40),
                  children: [const AttendanceViewToggle(), gap, ...history],
                ),
              ),
            ),
            SizedBox(
              width: 360,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 20, 28, 40),
                children: [
                  AttendanceTodayCard(memberId: memberId),
                  gap,
                  const AttendanceStatsRow(grid: true),
                  if (dayPanel != null) ...[gap, dayPanel],
                ],
              ),
            ),
          ]),
        ),
      );
    });
  }
}

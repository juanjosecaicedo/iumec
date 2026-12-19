import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/pray_now_provider.dart';
import '../providers/prayer_requests_provider.dart';
import '../providers/prayer_wall_provider.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/prayer_requests/pray_now/pray_now_progress.dart';
import '../widgets/prayer_requests/pray_now/pray_now_request_view.dart';
import '../widgets/prayer_requests/pray_now/pray_now_summary.dart';
import '../widgets/prayer_requests/pray_now/pray_now_timer.dart';

/// Opens a "pray now" session and refreshes the wall when it closes.
Future<void> openPrayNow(BuildContext context, int memberId) async {
  await Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => ChangeNotifierProvider(
      create: (_) => sl<PrayNowProvider>()..start(memberId),
      child: PrayNowScreen(memberId: memberId),
    ),
  ));
  final list = sl<PrayerRequestsProvider>();
  sl<PrayerWallProvider>().refreshQueue(memberId);
  list.loadWall(memberId, status: list.statusFilter, category: list.categoryFilter);
}

class PrayNowScreen extends StatelessWidget {
  final int memberId;
  const PrayNowScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<PrayNowProvider>();
    final request = session.current;

    return Scaffold(
      body: SafeArea(
        child: ChallengeReadable(
          maxWidth: 640,
          child: session.loading
              ? const Center(child: CircularProgressIndicator())
              : request == null
                  ? PrayNowSummary(session: session)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 20),
                      child: Column(
                        children: [
                          PrayNowProgress(index: session.index, total: session.queue.length),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(12, 32, 12, 16),
                              child: PrayNowRequestView(request: request),
                            ),
                          ),
                          PrayNowTimer(key: ValueKey(request.id)),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                              onPressed: session.sending ? null : () => session.prayCurrent(memberId),
                              child: Text(context.tr('Oré por esto')),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(minimumSize: const Size(120, 48)),
                            onPressed: session.sending ? null : session.skipCurrent,
                            child: Text(context.tr('Saltar')),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}

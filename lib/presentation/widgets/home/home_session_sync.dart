import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/statistics_provider.dart';

class HomeSessionSync extends StatefulWidget {
  final Widget child;
  const HomeSessionSync({super.key, required this.child});

  @override
  State<HomeSessionSync> createState() => _HomeSessionSyncState();
}

class _HomeSessionSyncState extends State<HomeSessionSync> {
  bool _statsRequestedForSession = false;
  String? _lastVerseContextKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final member = context.read<MemberSessionProvider>().profile;
      _lastVerseContextKey =
          '${member?.id}|${member?.churchId}|${member?.documentNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final member = context.watch<MemberSessionProvider>().profile;

    if (isAuthenticated && !_statsRequestedForSession) {
      _statsRequestedForSession = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<StatisticsProvider>().load();
      });
    } else if (!isAuthenticated && _statsRequestedForSession) {
      _statsRequestedForSession = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<StatisticsProvider>().reset();
      });
    }

    final currentKey =
        '${member?.id}|${member?.churchId}|${member?.documentNumber}';
    if (_lastVerseContextKey != null && _lastVerseContextKey != currentKey) {
      _lastVerseContextKey = currentKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<DailyVerseProvider>().loadToday(
            churchId: member?.churchId,
            memberId: member?.id,
            documentNumber: member?.documentNumber,
            forceRefresh: true,
          );
        }
      });
    }

    return widget.child;
  }
}


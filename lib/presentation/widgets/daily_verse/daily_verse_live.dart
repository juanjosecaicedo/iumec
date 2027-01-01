import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../../domain/entities/daily_verse_live_event.dart';
import '../../../domain/usecases/watch_daily_verse_usecase.dart';
import '../../providers/daily_verse_provider.dart';

/// Keeps the totals of today's verse up to date while [child] is on screen.
class DailyVerseLive extends StatefulWidget {
  final DailyVerseToday today;
  final Widget child;

  const DailyVerseLive({super.key, required this.today, required this.child});

  @override
  State<DailyVerseLive> createState() => _DailyVerseLiveState();
}

class _DailyVerseLiveState extends State<DailyVerseLive> {
  StreamSubscription<DailyVerseLiveEvent>? _live;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(DailyVerseLive old) {
    super.didUpdateWidget(old);
    // A stored verse may not know where the WebSocket is; the new one does.
    if (widget.today.appConfig.realtime?.uri != old.today.appConfig.realtime?.uri) _listen();
  }

  void _listen() {
    _live?.cancel();
    final verses = context.read<DailyVerseProvider>();
    _live = sl<WatchDailyVerseUseCase>()(widget.today.appConfig.realtime).listen((event) {
      switch (event) {
        case DailyVerseLiveConnected():
          unawaited(verses.refreshEngagement());
        case DailyVerseTotalsChanged():
          verses.applyLive(event);
      }
    });
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

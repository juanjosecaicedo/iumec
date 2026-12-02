import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/worship_ability.dart';
import '../../providers/worship_access_provider.dart';
import '../../providers/worship_agenda_provider.dart';
import '../../providers/worship_chats_provider.dart';
import '../../providers/worship_organize_provider.dart';
import '../../providers/worship_songs_provider.dart';

class WorshipSilentRefresh with WidgetsBindingObserver {
  final Future<void> Function() onTick;
  final Duration interval;
  Timer? _timer;
  bool _refreshing = false;

  WorshipSilentRefresh(
    this.onTick, {
    this.interval = const Duration(seconds: 30),
  });

  void start() {
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => unawaited(_tick()));
  }

  Future<void> _tick() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      await onTick();
    } finally {
      _refreshing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_tick());
      _schedule();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
  }
}

Future<void> refreshWorshipTab(int index, WorshipAccessProvider access) async {
  switch (index) {
    case 0:
      await sl<WorshipAgendaProvider>().load(silent: true);
      return;
    case 1:
      await sl<WorshipSongsProvider>().refreshSilently();
      return;
    case 2:
      await sl<WorshipChatsProvider>().load(silent: true);
      return;
    case 3:
      await sl<WorshipOrganizeProvider>().load(
        canSchedule: access.can(WorshipAbility.schedule),
        canSettings: access.can(WorshipAbility.manageSettings),
        silent: true,
      );
      return;
    default:
      return;
  }
}

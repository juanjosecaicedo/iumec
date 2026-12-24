import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/usecases/watch_member_online_usecase.dart';

/// Under the name of a one to one chat, as in WhatsApp: "en línea" while the
/// other person has the app open, else "últ. vez hoy a las 10:30".
class WorshipChatPresenceLine extends StatefulWidget {
  final int memberId;
  final DateTime? lastSeenAt;
  final Stream<bool> Function(int memberId)? watch; // tests
  final Color? color; // the chat bar paints it green

  const WorshipChatPresenceLine({
    super.key,
    required this.memberId,
    this.lastSeenAt,
    this.watch,
    this.color,
  });

  @override
  State<WorshipChatPresenceLine> createState() => _State();
}

class _State extends State<WorshipChatPresenceLine> {
  StreamSubscription<bool>? _sub;
  bool _online = false;
  late DateTime? _lastSeen = widget.lastSeenAt;

  @override
  void initState() {
    super.initState();
    final watch = widget.watch ??
        (sl.isRegistered<WatchMemberOnlineUseCase>()
            ? sl<WatchMemberOnlineUseCase>().call
            : null);
    _sub = watch?.call(widget.memberId).listen((online) {
      if (!mounted) return;
      setState(() {
        if (_online && !online) _lastSeen = DateTime.now(); // just left
        _online = online;
      });
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  String? _text(BuildContext context) {
    if (_online) return context.tr('en línea');
    final seen = _lastSeen;
    if (seen == null) return null;
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).languageCode;
    final hour = worshipChatHour(seen, locale);
    final key = isSameDay(seen, now)
        ? 'últ. vez hoy a las {hour}'
        : isSameDay(seen, now.subtract(const Duration(days: 1)))
        ? 'últ. vez ayer a las {hour}'
        : 'últ. vez el {day} a las {hour}';
    return context
        .tr(key)
        .replaceAll('{hour}', hour)
        .replaceAll('{day}', worshipChatDayLabel(seen, now, locale, today: '', yesterday: ''));
  }

  @override
  Widget build(BuildContext context) {
    final text = _text(context);
    if (text == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: widget.color ?? cs.onSurfaceVariant),
      ),
    );
  }
}

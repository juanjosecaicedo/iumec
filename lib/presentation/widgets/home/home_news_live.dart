import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/news_live_event.dart';
import '../news/news_live_mixin.dart';

/// Hears the news while it is on screen: what changed in one goes to [onEvent],
/// and [onRefresh] runs when the list has to be read again.
class HomeNewsLive extends StatefulWidget {
  final ValueChanged<NewsLiveEvent> onEvent;
  final VoidCallback onRefresh;

  const HomeNewsLive({super.key, required this.onEvent, required this.onRefresh});

  @override
  State<HomeNewsLive> createState() => _HomeNewsLiveState();
}

class _HomeNewsLiveState extends State<HomeNewsLive> with NewsLiveMixin {
  @override
  void onNewsLive(NewsLiveEvent event) => switch (event.change) {
    NewsLiveChange.entry || NewsLiveChange.connected => settle(widget.onRefresh),
    _ => widget.onEvent(event),
  };

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/news_live_event.dart';
import '../../../domain/usecases/watch_news_usecase.dart';

/// Listens to the news while a screen is open.
mixin NewsLiveMixin<T extends StatefulWidget> on State<T> {
  StreamSubscription<NewsLiveEvent>? _live;
  Timer? _settle;

  void onNewsLive(NewsLiveEvent event);

  @override
  void initState() {
    super.initState();
    _live = sl<WatchNewsUseCase>()().listen((event) {
      if (mounted) onNewsLive(event);
    });
  }

  /// Runs [action] once things calm down, so a burst of changes asks the API once.
  void settle(VoidCallback action) {
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 400), () {
      if (mounted) action();
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    _live?.cancel();
    super.dispose();
  }
}

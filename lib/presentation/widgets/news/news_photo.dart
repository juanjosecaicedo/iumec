import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_engagement_provider.dart';
import 'news_image.dart';

/// The picture of a post. Two taps like it, as in any social network; one tap
/// does [onTap].
class NewsPhoto extends StatefulWidget {
  final News news;
  final String url;
  final VoidCallback onTap;

  const NewsPhoto({super.key, required this.news, required this.url, required this.onTap});

  @override
  State<NewsPhoto> createState() => _NewsPhotoState();
}

class _NewsPhotoState extends State<NewsPhoto> with SingleTickerProviderStateMixin {
  late final _heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  late final _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.15).chain(CurveTween(curve: Curves.easeOut)), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
  ]).animate(_heart);

  late final _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
  ]).animate(_heart);

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  /// Two taps only like: taking it back needs the heart button.
  Future<void> _like() async {
    if (!MediaQuery.disableAnimationsOf(context)) _heart.forward(from: 0);
    final provider = sl<NewsEngagementProvider>();
    if (provider.of(widget.news).isLiked) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await provider.toggleLike(widget.news);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: _like,
      child: Stack(
        alignment: Alignment.center,
        children: [
          NewsImage(url: widget.url),
          IgnorePointer(
            child: FadeTransition(
              opacity: _opacity,
              child: ScaleTransition(
                scale: _scale,
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 104,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black38, blurRadius: 18)],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

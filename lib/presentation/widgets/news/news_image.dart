import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../core/cache/news_image_cache.dart';
import '../../../core/l10n/app_strings.dart';

/// Picture of a news entry in a frame of limited height: the picture adapts to
/// the frame, never the other way round, so a tall poster does not stretch the
/// post. Whole, it opens in the photo viewer.
class NewsImage extends StatefulWidget {
  /// The tallest (4:5) and the widest (1.91:1) frame.
  static const tallest = 4 / 5;
  static const widest = 1.91;

  /// A post is never wider, not even on a computer.
  static const maxWidth = 520.0;

  final String url;
  const NewsImage({super.key, required this.url});

  /// Shape of the frame for a picture of [width] by [height].
  static double frameFor(num width, num height) =>
      width <= 0 || height <= 0 ? tallest : (width / height).clamp(tallest, widest).toDouble();

  @override
  State<NewsImage> createState() => _NewsImageState();
}

class _NewsImageState extends State<NewsImage> {
  /// Frames already worked out: a post that scrolls back does not jump.
  static final _frames = <String, double>{};

  late ImageProvider _picture;
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_measure, onError: (_, _) => _fail());
  bool _failed = false;

  /// The link is signed again now and then, but the picture is the same.
  String get _key => NewsImageCache.keyFor(widget.url);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream == null) _listen();
  }

  @override
  void didUpdateWidget(NewsImage old) {
    super.didUpdateWidget(old);
    if (NewsImageCache.keyFor(old.url) != _key || (_failed && old.url != widget.url)) _listen();
  }

  void _listen() {
    _failed = false;
    final width = math.min(MediaQuery.sizeOf(context).width, NewsImage.maxWidth);
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).round();
    _picture = NewsImageCache.provider(widget.url, width: pixels);
    _stream?.removeListener(_listener);
    _stream = _picture.resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  void _measure(ImageInfo info, bool synchronous) {
    double? frame;
    try {
      frame = NewsImage.frameFor(info.image.width, info.image.height);
    } on UnsupportedError {
      // On the web, a picture from another server may not tell its size.
    }
    info.dispose();
    if (frame == null || _frames[_key] == frame) return;
    _frames[_key] = frame;
    if (!synchronous && mounted) setState(() {});
  }

  void _fail() {
    if (mounted) setState(() => _failed = true);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const SizedBox.shrink();
    return AspectRatio(
      aspectRatio: _frames[_key] ?? NewsImage.tallest,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Image(
          image: _picture,
          fit: BoxFit.cover,
          semanticLabel: context.tr('Imagen de la noticia'),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

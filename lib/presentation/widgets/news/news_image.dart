import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Picture of a news entry. In the feed it is cropped to 16:9; in the detail
/// it fills the width at its full height, because posters carry text.
class NewsImage extends StatelessWidget {
  final String url;
  final bool whole;

  const NewsImage({super.key, required this.url, this.whole = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final image = Image.network(webHtmlElementStrategy: WebHtmlElementStrategy.fallback, 
      url,
      fit: whole ? BoxFit.fitWidth : BoxFit.cover,
      width: double.infinity,
      semanticLabel: context.tr('Imagen de la noticia'),
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    if (!whole) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(color: cs.surfaceContainer, child: image),
      );
    }
    return image;
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/l10n/app_strings.dart';

/// A photo, full screen, with pinch to zoom. [picture] is where it comes from
/// when it has a cache of its own.
Future<void> openWorshipChatImage(BuildContext context, String url, String name, {ImageProvider? picture}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _WorshipChatImageViewer(url: url, name: name, picture: picture),
      ),
    );

class _WorshipChatImageViewer extends StatelessWidget {
  final String url;
  final String name;
  final ImageProvider? picture;

  const _WorshipChatImageViewer({required this.url, required this.name, this.picture});

  /// White icons and title on black: the app's theme paints icon buttons in
  /// ink, over their own color, so the whole viewer gets its own theme.
  static ThemeData _dark(ThemeData base) => base.copyWith(
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Colors.white),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Theme(data: _dark(Theme.of(context)), child: Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        // The theme paints titles and icon buttons in ink, unreadable on black.
        leading: const CloseButton(color: Colors.white),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: context.tr('Abrir en otra app'),
            color: Colors.white,
            icon: const Icon(Icons.open_in_new),
            onPressed: () => launchUrl(
              Uri.parse(url),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: Image(
            image: picture ?? CachedNetworkImageProvider(url),
            fit: BoxFit.contain,
            frameBuilder: (_, child, frame, ready) =>
                ready || frame != null ? child : const CircularProgressIndicator(color: Colors.white),
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Colors.white, size: 40),
          ),
        ),
      ),
    ));
  }
}

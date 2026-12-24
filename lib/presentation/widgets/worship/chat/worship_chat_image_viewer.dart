import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/l10n/app_strings.dart';

/// A photo of the chat, full screen, with pinch to zoom.
Future<void> openWorshipChatImage(BuildContext context, String url, String name) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _WorshipChatImageViewer(url: url, name: name),
      ),
    );

class _WorshipChatImageViewer extends StatelessWidget {
  final String url;
  final String name;

  const _WorshipChatImageViewer({required this.url, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            placeholder: (_, _) => const CircularProgressIndicator(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

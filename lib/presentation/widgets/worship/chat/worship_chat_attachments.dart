import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'worship_chat_file_row.dart';
import 'worship_chat_image_viewer.dart';

/// Photos and files of a message: the server's, or the ones still sending.
class WorshipChatAttachments extends StatelessWidget {
  final WorshipChatMessage message;
  final Color color;

  const WorshipChatAttachments(this.message, {super.key, required this.color});

  static const _photo = BoxConstraints(maxWidth: 240, maxHeight: 240);

  Widget _image(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(constraints: _photo, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in message.attachments)
          if (a.isImage)
            _image(
              Semantics(
                button: true,
                label: a.fileName,
                child: InkWell(
                  onTap: () => openWorshipChatImage(context, a.url, a.fileName),
                  child: CachedNetworkImage(
                    imageUrl: a.url,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => const SizedBox.square(dimension: 160),
                    errorWidget: (_, _, _) => const SizedBox.square(
                      dimension: 120,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            )
          else
            WorshipChatFileRow(
              name: a.fileName,
              size: a.fileSize,
              color: color,
              onTap: () => launchUrl(
                Uri.parse(a.url),
                mode: LaunchMode.externalApplication,
              ),
            ),
        for (final f in message.pendingFiles)
          if (isChatImageName(f.name))
            _image(Image.memory(f.bytes, fit: BoxFit.cover))
          else
            WorshipChatFileRow(name: f.name, size: f.bytes.length, color: color),
      ],
    );
  }
}

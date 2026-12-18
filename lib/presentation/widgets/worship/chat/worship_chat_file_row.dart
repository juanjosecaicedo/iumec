import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/chat_file_picker.dart';

/// A document or audio in a bubble: tap to open it with the device's apps.
class WorshipChatFileRow extends StatelessWidget {
  final String name;
  final int size;
  final Color color;
  final VoidCallback? onTap;

  const WorshipChatFileRow({
    super.key,
    required this.name,
    required this.size,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final audio = const ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac']
        .contains(chatFileExtension(name));
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                audio ? Icons.audio_file_outlined : Icons.description_outlined,
                color: color,
                size: 22,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
                    ),
                    Text(
                      formatChatFileSize(size),
                      style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.7)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

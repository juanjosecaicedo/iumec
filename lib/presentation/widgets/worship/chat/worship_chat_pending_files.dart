import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_upload.dart';

/// Files chosen for the next message, each removable before sending.
class WorshipChatPendingFiles extends StatelessWidget {
  final List<WorshipUpload> files;
  final ValueChanged<int> onRemove;

  const WorshipChatPendingFiles({
    super.key,
    required this.files,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        itemCount: files.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = files[i];
          return InputChip(
            avatar: isChatImageName(f.name)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.memory(f.bytes, width: 24, height: 24, fit: BoxFit.cover),
                  )
                : Icon(Icons.description_outlined, color: cs.onSurfaceVariant),
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(f.name, overflow: TextOverflow.ellipsis),
            ),
            deleteButtonTooltipMessage: '${context.tr('Quitar')} ${f.name}',
            onDeleted: () => onRemove(i),
          );
        },
      ),
    );
  }
}

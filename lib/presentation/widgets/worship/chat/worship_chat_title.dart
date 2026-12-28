import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import 'worship_chat_meta_line.dart';

/// Name of the chat and its line; a team's title also opens its people.
class WorshipChatTitle extends StatelessWidget {
  final String? title;
  final WorshipChatSubjectMeta? meta;
  final VoidCallback? onTap;

  /// A line under the name instead of [meta] (en línea, última vez).
  final Widget? status;

  /// The chat's photo or initials before the name.
  final Widget? leading;

  const WorshipChatTitle({
    super.key,
    this.title,
    this.meta,
    this.onTap,
    this.status,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final meta = this.meta;
    // Native colors: the name in ink, the line under it in gray.
    final cs = Theme.of(context).colorScheme;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title == null || title.isEmpty ? context.tr('Conversación') : title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700),
        ),
        if (status != null) status!,
        if (meta != null && status == null) WorshipChatMetaLine(meta),
      ],
    );
    final lead = leading;
    final texts = lead == null
        ? column
        : Row(
            children: [
              lead,
              const SizedBox(width: 12),
              Flexible(child: column),
            ],
          );
    if (onTap == null) return texts;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(
          alignment: Alignment.centerLeft,
          heightFactor: 1,
          child: texts,
        ),
      ),
    );
  }
}

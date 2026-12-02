import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import 'worship_chat_meta_line.dart';

/// Thin strip with the date and head count above the embedded plan chat.
class PlanChatMetaHeader extends StatelessWidget {
  final WorshipChatSubjectMeta meta;
  const PlanChatMetaHeader(this.meta, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: WorshipChatMetaLine(meta),
  );
}

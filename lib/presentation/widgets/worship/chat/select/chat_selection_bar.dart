import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_chats_provider.dart';
import 'chat_delete_dialog.dart';
import 'chat_selection.dart';

/// The top bar while chats are picked, as in WhatsApp: back, how many, and
/// the actions on them.
class ChatSelectionBar extends StatelessWidget implements PreferredSizeWidget {
  final ChatSelection selection;
  final WorshipChatsProvider provider;

  const ChatSelectionBar({super.key, required this.selection, required this.provider});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final count = selection.value.length;
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        tooltip: context.tr('Cancelar selección'),
        icon: const Icon(Icons.arrow_back),
        onPressed: selection.clear,
      ),
      title: Semantics(
        liveRegion: true,
        label: context.tr('{n} seleccionados').replaceAll('{n}', '$count'),
        excludeSemantics: true,
        child: Text('$count'),
      ),
      actions: [
        IconButton(
          tooltip: context.tr(count == 1 ? 'Eliminar chat' : 'Eliminar chats'),
          icon: const Icon(Icons.delete_outline),
          onPressed: () => deleteSelectedChats(context, selection, provider),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

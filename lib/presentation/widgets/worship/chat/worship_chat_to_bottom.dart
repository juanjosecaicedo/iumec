import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Back to the newest message, once the member is far up the chat.
class WorshipChatToBottom extends StatelessWidget {
  final ScrollController scroll;

  const WorshipChatToBottom({super.key, required this.scroll});

  void _go(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? scroll.jumpTo(0)
      : scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Positioned(
      right: 14,
      bottom: 14,
      child: ListenableBuilder(
        listenable: scroll,
        builder: (context, _) {
          final far = scroll.hasClients && scroll.offset > 600;
          if (!far) return const SizedBox.shrink();
          return Material(
            color: cs.surface,
            shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
            elevation: 2,
            child: IconButton(
              tooltip: context.tr('Ir al final del chat'),
              icon: const Icon(Icons.keyboard_arrow_down),
              onPressed: () => _go(context),
            ),
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// On tablets and computers, a react button appears beside the message while
/// the mouse is over it, so nobody has to right click.
class ChatHoverReact extends StatefulWidget {
  final bool mine;
  final VoidCallback onReact;
  final Widget child;

  const ChatHoverReact({super.key, required this.mine, required this.onReact, required this.child});

  @override
  State<ChatHoverReact> createState() => _ChatHoverReactState();
}

class _ChatHoverReactState extends State<ChatHoverReact> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_hover)
            Positioned(
              top: 0,
              bottom: 0,
              left: widget.mine ? 0 : null,
              right: widget.mine ? null : 0,
              child: Center(
                child: IconButton(
                  tooltip: context.tr('Reaccionar'),
                  onPressed: widget.onReact,
                  style: IconButton.styleFrom(
                    backgroundColor: cs.surface,
                    foregroundColor: cs.onSurfaceVariant,
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                  icon: const Icon(Icons.add_reaction_outlined, size: 20),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

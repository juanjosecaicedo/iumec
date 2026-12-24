import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'worship_chat_jump.dart';
import 'worship_chat_message_list.dart';

/// Going to a quoted message: loads it if needed, centers it and tints it for
/// a moment, as in WhatsApp.
mixin WorshipChatJumpHost on State<WorshipChatMessageList> {
  final scroll = ScrollController();
  late final jumper = WorshipChatJumper(scroll);
  int? highlighted;
  Timer? _fade;

  void disposeJumps() {
    _fade?.cancel();
    scroll.dispose();
  }

  Future<void> jumpTo(int id) async {
    final messenger = ScaffoldMessenger.of(context);
    final missing = context.tr('No se encontró el mensaje original');
    final animate = !MediaQuery.disableAnimationsOf(context);
    final here = widget.messages.any((m) => m.id == id) ||
        (await widget.onLoadUntil?.call(id) ?? false);
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!here || !await jumper.reveal(id, animate: animate)) {
      messenger.showSnackBar(SnackBar(content: Text(missing)));
      return;
    }
    if (!mounted) return;
    setState(() => highlighted = id);
    _fade?.cancel();
    _fade = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => highlighted = null);
    });
  }
}

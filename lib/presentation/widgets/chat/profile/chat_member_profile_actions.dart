import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/chat_member_profile.dart';
import '../../../../domain/usecases/start_member_direct_usecase.dart';
import '../../../screens/worship/worship_chat_screen.dart';
import '../../worship/chat/worship_chat_image_viewer.dart';

/// "Mensaje" opens the one to one chat with them; "Ver foto", their photo.
class ChatMemberProfileActions extends StatelessWidget {
  final ChatMemberProfile profile;

  const ChatMemberProfileActions({super.key, required this.profile});

  Future<void> _message(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr('No se pudo abrir el chat.');
    try {
      final chat = await sl<StartMemberDirectUseCase>()(profile.id);
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => WorshipChatScreen.forChat(chat)),
      );
    } on Failure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = profile.avatarUrl;
    final actions = [
      if (profile.canMessage)
        _action(context, Icons.chat_bubble_outline, 'Mensaje', () => _message(context)),
      if (photo != null)
        _action(
          context,
          Icons.photo_outlined,
          'Ver foto',
          () => openWorshipChatImage(context, photo, profile.name),
        ),
    ];
    if (actions.isEmpty) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        children: [
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: a),
          ],
        ],
      ),
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) =>
      OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon), const SizedBox(height: 4), Text(context.tr(label))],
        ),
      );
}

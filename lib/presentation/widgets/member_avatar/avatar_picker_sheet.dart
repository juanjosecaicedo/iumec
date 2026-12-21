import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../providers/member_avatar_provider.dart';
import 'avatar_picker_body.dart';

/// Opens "Cambiar avatar": the pack or a photo of their own. Kept at a
/// reading width on tablets and computers, scrollable on short screens.
Future<void> showAvatarPickerSheet(
  BuildContext context, {
  required int memberId,
  required String name,
  required MemberAvatar current,
}) {
  final provider = sl<MemberAvatarProvider>()..loadPresets();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheet) => ChangeNotifierProvider.value(
      value: provider,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => AvatarPickerBody(
          scrollController: controller,
          memberId: memberId,
          name: name,
          current: current,
          title: sheet.tr('Cambiar avatar'),
        ),
      ),
    ),
  );
}

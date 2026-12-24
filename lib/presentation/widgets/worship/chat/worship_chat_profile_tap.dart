import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'worship_chat_scope.dart';

/// Opens the profile of the member who wrote; staff have none, so stay plain.
class WorshipChatProfileTap extends StatelessWidget {
  final int? memberId;
  final String name;
  final Widget child;

  const WorshipChatProfileTap({
    super.key,
    required this.memberId,
    required this.name,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final open = WorshipChatScope.maybeOf(context)?.onOpenProfile;
    final id = memberId;
    if (open == null || id == null) return child;
    return Semantics(
      button: true,
      label: context.tr('Ver perfil de {name}').replaceAll('{name}', name),
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => open(id),
          child: child,
        ),
      ),
    );
  }
}

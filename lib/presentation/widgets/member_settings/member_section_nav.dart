import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'member_profile_section.dart';

/// Section switcher: a row of pills on phones, a vertical list on wide screens.
class MemberSectionNav extends StatelessWidget {
  final MemberProfileSection selected;
  final ValueChanged<MemberProfileSection> onSelected;
  final bool vertical;

  const MemberSectionNav({
    super.key,
    required this.selected,
    required this.onSelected,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final s in MemberProfileSection.values)
        _item(context, s),
    ];
    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      );
    }
    return Row(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: item),
        ],
      ],
    );
  }

  Widget _item(BuildContext context, MemberProfileSection s) {
    final cs = Theme.of(context).colorScheme;
    final active = s == selected;
    final shape = vertical
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
        : StadiumBorder(
            side: active
                ? BorderSide.none
                : BorderSide(color: cs.outline),
          );
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        key: ValueKey('profile_section_${s.name}'),
        color: active ? cs.primaryContainer : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: () => onSelected(s),
          child: Container(
            height: 44,
            alignment: vertical ? Alignment.centerLeft : Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: vertical ? 14 : 8),
            child: Text(
              context.tr(s.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? cs.primary : cs.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

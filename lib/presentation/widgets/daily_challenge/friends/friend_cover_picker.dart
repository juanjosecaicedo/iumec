import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'friend_cover.dart';

/// Six covers in a grid; the chosen one gets a ring.
class FriendCoverPicker extends StatelessWidget {
  static const covers = ['flame', 'star', 'bible', 'crown', 'mountain', 'leaf'];
  static const _names = {'flame': 'Llama', 'star': 'Estrella', 'bible': 'Biblia', 'crown': 'Corona', 'mountain': 'Montaña', 'leaf': 'Hoja'};

  final String value;
  final ValueChanged<String> onChanged;

  const FriendCoverPicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: [
        for (final cover in covers)
          Semantics(
            button: true,
            selected: cover == value,
            label: '${context.tr('Portada')} ${context.tr(_names[cover]!)}',
            child: GestureDetector(
              onTap: () => onChanged(cover),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cover == value ? cs.primary : cs.outlineVariant, width: cover == value ? 3 : 1),
                ),
                child: FriendCover(cover: cover, width: double.infinity, height: double.infinity, radius: 12, iconSize: 28),
              ),
            ),
          ),
      ],
    );
  }
}

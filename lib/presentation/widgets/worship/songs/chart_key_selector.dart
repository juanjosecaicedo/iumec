import 'package:material_ui/material_ui.dart';

/// The 12 keys of the song's mode; the playing one is selected.
class ChartKeySelector extends StatelessWidget {
  static const _major = [
    'C',
    'Db',
    'D',
    'Eb',
    'E',
    'F',
    'F#',
    'G',
    'Ab',
    'A',
    'Bb',
    'B',
  ];

  final String defaultKey;
  final String selected;
  final ValueChanged<String> onSelected;

  const ChartKeySelector({
    super.key,
    required this.defaultKey,
    required this.selected,
    required this.onSelected,
  });

  List<String> get _keys {
    final minor = defaultKey.endsWith('m');
    final keys = [for (final k in _major) minor ? '${k}m' : k];
    return keys.contains(selected) ? keys : [selected, ...keys];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _keys.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final key = _keys[i];
          final on = key == selected;
          return Semantics(
            button: true,
            selected: on,
            label: key,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelected(key),
              child: Container(
                width: key.length > 2 ? 52 : 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? cs.primaryContainer : cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  key,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: on ? cs.onPrimaryContainer : cs.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

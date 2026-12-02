import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Search box that reports the text once typing pauses.
class SongSearchField extends StatefulWidget {
  final ValueChanged<String> onChanged;
  const SongSearchField({super.key, required this.onChanged});

  @override
  State<SongSearchField> createState() => _SongSearchFieldState();
}

class _SongSearchFieldState extends State<SongSearchField> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    autofocus: true,
    decoration: InputDecoration(
      hintText: context.tr('Buscar canción'),
      prefixIcon: const Icon(Icons.search),
    ),
    onChanged: (q) {
      _debounce?.cancel();
      _debounce = Timer(
        const Duration(milliseconds: 350),
        () => widget.onChanged(q),
      );
    },
  );
}

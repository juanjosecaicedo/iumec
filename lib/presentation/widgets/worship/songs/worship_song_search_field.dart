import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Search box that reports the text only after the user stops typing.
class WorshipSongSearchField extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final Duration debounce;
  final String hintKey;

  const WorshipSongSearchField({
    super.key,
    required this.onChanged,
    this.debounce = const Duration(milliseconds: 400),
    this.hintKey = 'Título, artista o letra',
  });

  @override
  State<WorshipSongSearchField> createState() => _WorshipSongSearchFieldState();
}

class _WorshipSongSearchFieldState extends State<WorshipSongSearchField> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _changed(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: _changed,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: context.tr(widget.hintKey),
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_contrast.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// A colour typed as hex (#1E3A8A) with its swatch, like the web's field.
class HexColorField extends StatefulWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const HexColorField({super.key, required this.label, required this.value, required this.onChanged});

  @override
  State<HexColorField> createState() => _HexColorFieldState();
}

class _HexColorFieldState extends State<HexColorField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(HexColorField old) {
    super.didUpdateWidget(old);
    // A palette changed the colour from outside.
    if (widget.value.toUpperCase() != _controller.text.toUpperCase()) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final valid = isValidHexColor(_controller.text);
    return TextField(
      controller: _controller,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')), LengthLimitingTextInputFormatter(7)],
      decoration: InputDecoration(
        labelText: context.tr(widget.label),
        errorText: valid ? null : context.tr('Usa un color como #1E3A8A'),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: DailyVerseThemeHelper.parseHexColor(valid ? _controller.text : null, fallback: cs.surface),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: cs.outlineVariant),
            ),
          ),
        ),
      ),
      onChanged: (v) {
        setState(() {});
        if (isValidHexColor(v)) widget.onChanged(v.startsWith('#') ? v.toUpperCase() : '#${v.toUpperCase()}');
      },
    );
  }
}

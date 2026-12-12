import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// A text whose ★ are painted in the star yellow; the rest keeps [style].
class WsStarText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  const WsStarText(this.text, {super.key, this.style, this.textAlign, this.maxLines});

  @override
  Widget build(BuildContext context) {
    final parts = text.split('★');
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const TextSpan(text: '★', style: TextStyle(color: LuminaFaithDesignSystem.starYellow)),
          TextSpan(text: parts[i]),
        ],
      ]),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

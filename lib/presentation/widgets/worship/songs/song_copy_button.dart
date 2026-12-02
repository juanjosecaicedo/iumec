import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Compact "Copiar" button of the shared library rows (36 px high).
class SongCopyButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SongCopyButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Text(context.tr('Copiar')),
      ),
    );
  }
}

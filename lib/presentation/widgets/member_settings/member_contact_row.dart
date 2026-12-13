import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// A contact value the member sees but changes only through a code.
class MemberContactRow extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onChange;

  const MemberContactRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final shown = value?.trim().isNotEmpty == true
        ? value!.trim()
        : context.tr('Sin registrar');
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                Text(
                  shown,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyLarge,
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
            onPressed: onChange,
            child: Text(context.tr('Cambiar')),
          ),
        ],
      ),
    );
  }
}

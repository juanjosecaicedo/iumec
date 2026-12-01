import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Previous / next, and on the last question the button to review and send.
class AssessmentNavBar extends StatelessWidget {
  final bool canGoBack;
  final bool isLast;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  const AssessmentNavBar({
    super.key,
    required this.canGoBack,
    required this.isLast,
    required this.busy,
    required this.onBack,
    required this.onNext,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(54);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          if (canGoBack) ...[
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: size),
                onPressed: busy ? null : onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(context.tr('Anterior')),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: size, textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              onPressed: busy ? null : (isLast ? onFinish : onNext),
              child: busy
                  ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(isLast ? context.tr('Revisar y enviar') : context.tr('Siguiente')),
            ),
          ),
        ],
      ),
    );
  }
}

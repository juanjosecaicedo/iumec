import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_checkin.dart';
import '../../providers/kids_checkin_provider.dart';
import 'kids_error_text.dart';

/// "Your child needs you": the guardian answers whether they are on their way.
class KidAlertCard extends StatefulWidget {
  final KidAlert alert;
  final int memberId;
  const KidAlertCard({super.key, required this.alert, required this.memberId});

  @override
  State<KidAlertCard> createState() => _KidAlertCardState();
}

class _KidAlertCardState extends State<KidAlertCard> {
  bool _sending = false;

  Future<void> _answer(bool onMyWay) async {
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    final sent = context.tr(onMyWay ? 'Le avisamos al maestro que vas en camino' : 'Avisamos al otro acudiente');
    try {
      await context.read<KidsCheckinProvider>().respond(widget.memberId, widget.alert, onMyWay: onMyWay);
      messenger.showSnackBar(SnackBar(content: Text(sent)));
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(Icons.notifications_active_outlined, color: scheme.onErrorContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.tr('Tu hijo te necesita'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onErrorContainer)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(widget.alert.message ?? widget.alert.reasonLabel, style: TextStyle(color: scheme.onErrorContainer)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _sending ? null : () => _answer(true),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(context.tr('Voy en camino')),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _sending ? null : () => _answer(false),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(context.tr('No puedo ir')),
            ),
          ],
        ),
      ),
    );
  }
}

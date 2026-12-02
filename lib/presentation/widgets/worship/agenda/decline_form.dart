import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'agenda_date_text.dart';
import 'decline_unavailability_notice.dart';
import '../../../../domain/entities/worship_assignment.dart';
import 'decline_reason_chips.dart';
import 'decline_buttons.dart';
import 'decline_reason.dart';

/// Reason chips and note of the decline sheet.
class DeclineForm extends StatefulWidget {
  final WorshipAssignment assignment;
  final List<DateTime> serviceDates;
  const DeclineForm({
    super.key,
    required this.assignment,
    this.serviceDates = const [],
  });

  @override
  State<DeclineForm> createState() => _DeclineFormState();
}

class _DeclineFormState extends State<DeclineForm> {
  final _note = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final by = widget.assignment.publishedBy;
    final notice = by == null
        ? context.tr(
            'Quien programa recibirá un aviso para buscar un reemplazo.',
          )
        : '$by ${context.tr('recibirá un aviso para buscar un reemplazo.')}';
    final locale = Localizations.localeOf(context).toLanguageTag();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24,
      ).copyWith(bottom: 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Rechazar este servicio'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.assignment.planTitle} · ${agendaDateText(locale, widget.assignment.planStartsAt)}. $notice',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('Motivo'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          DeclineReasonChips(
            selected: _reason,
            onChanged: (r) => setState(() => _reason = r),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: context.tr('Nota para quien programa (opcional)'),
            ),
          ),
          const SizedBox(height: 12),
          DeclineUnavailabilityNotice(serviceDates: widget.serviceDates),
          const SizedBox(height: 16),
          DeclineButtons(
            onConfirm: () => Navigator.pop(
              context,
              composeDeclineReason(
                _reason == null ? null : context.tr(_reason!),
                _note.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

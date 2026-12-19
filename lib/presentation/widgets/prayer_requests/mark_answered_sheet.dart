import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_request.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/prayer_requests_provider.dart';
import 'mark_answered_form.dart';

/// What the author filled in when marking a request as answered.
class MarkAnsweredResult {
  final String note;
  final bool shareAsTestimony;
  final bool anonymous;

  const MarkAnsweredResult({required this.note, required this.shareAsTestimony, required this.anonymous});
}

/// Opens the "answered prayer" sheet and saves the answer (and testimony, if chosen).
Future<void> markPrayerAnswered(BuildContext context, PrayerRequest request) async {
  final memberId = context.read<MemberSessionProvider>().profile?.id;
  if (memberId == null) return;

  final result = await showModalBottomSheet<MarkAnsweredResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => MarkAnsweredForm(request: request),
  );
  if (result == null || !context.mounted) return;

  final p = sl<PrayerRequestsProvider>();
  final ok = await p.markAnswered(
    id: request.id,
    memberId: memberId,
    answeredNote: result.note.isEmpty ? null : result.note,
    shareAsTestimony: result.shareAsTestimony,
    testimonyAnonymous: result.anonymous,
  );
  if (!context.mounted) return;

  final msg = !ok
      ? (p.actionError ?? context.tr('No se pudo marcar como respondida'))
      : result.shareAsTestimony
          ? context.tr('¡Gracias por compartirlo! Tu testimonio se publicará cuando un líder lo apruebe.')
          : context.tr('Petición marcada como respondida');
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

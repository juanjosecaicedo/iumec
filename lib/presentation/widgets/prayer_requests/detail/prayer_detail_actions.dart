import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/prayer_request.dart';
import '../../../providers/prayer_detail_provider.dart';
import '../../../providers/prayer_requests_provider.dart';
import 'prayer_update_sheet.dart';

/// Sends an encouragement or an update and keeps the wall lists in step.
class PrayerDetailActions {
  final BuildContext context;
  final PrayerRequest request;
  final int memberId;

  const PrayerDetailActions(this.context, this.request, this.memberId);

  Future<bool> sendEncouragement(String body) async {
    final detail = context.read<PrayerDetailProvider>();
    final created = await detail.sendEncouragement(request.id, memberId, body);
    if (!context.mounted) return false;
    if (created == null) {
      _toast(detail.error ?? context.tr('No se pudo enviar.'));
      return false;
    }
    if (created.isPending) {
      _toast(context.tr('Tu mensaje se publicará cuando un líder lo revise.'));
    } else {
      context.read<PrayerRequestsProvider>().applyUpdate(
            request.copyWith(encouragementsCount: request.encouragementsCount + 1),
          );
    }
    return true;
  }

  Future<void> addUpdate() async {
    final body = await showPrayerUpdateSheet(context);
    if (body == null || !context.mounted) return;
    final detail = context.read<PrayerDetailProvider>();
    final created = await detail.sendUpdate(request.id, memberId, body);
    if (!context.mounted) return;
    if (created == null) {
      _toast(detail.error ?? context.tr('No se pudo enviar.'));
      return;
    }
    context.read<PrayerRequestsProvider>().applyUpdate(request.copyWith(
          updatesCount: request.updatesCount + 1,
          latestUpdateBody: created.body,
          latestUpdateAt: created.createdAt,
        ));
    _toast(context.tr('Actualización publicada'));
  }

  void _toast(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

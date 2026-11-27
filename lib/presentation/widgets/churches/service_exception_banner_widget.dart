import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/service_exception.dart';

class ServiceExceptionBannerWidget extends StatelessWidget {
  final ServiceException exception;
  final String? serviceName;

  const ServiceExceptionBannerWidget({
    super.key,
    required this.exception,
    this.serviceName,
  });

  @override
  Widget build(BuildContext context) {
    final isCancel = exception.isCancelled;
    final baseColor = isCancel
        ? LuminaFaithDesignSystem.error
        : LuminaFaithDesignSystem.warning;
    final fg = LuminaFaithDesignSystem.adaptiveAccent(context, baseColor);
    final bg = LuminaFaithDesignSystem.adaptiveTintedBg(context, baseColor);
    final icon = isCancel
        ? Icons.event_busy_outlined
        : (exception.isReplacedByEvent
            ? Icons.celebration_outlined
            : Icons.schedule_outlined);

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusDefault),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _buildMessage(context),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildMessage(BuildContext context) {
    final date = exception.shortDateLabel;
    final reason = exception.reason?.trim() ?? '';
    final prefix = serviceName != null ? '$date ($serviceName): ' : '$date: ';
    if (exception.isReplacedByEvent) {
      final ev = (exception.replacementEventTitle?.trim().isNotEmpty ?? false)
          ? exception.replacementEventTitle!.trim()
          : (reason.isNotEmpty ? reason : context.tr('Evento especial'));
      return '$prefix${context.tr('Reemplazado por')} $ev';
    }
    if (exception.isRescheduled) {
      final rawStart = exception.overrideStartTime ?? '';
      final start = rawStart.isNotEmpty ? formatServiceTime(rawStart) : '';
      final extra = reason.isNotEmpty ? ' • $reason' : '';
      return '$prefix${context.tr('Horario especial')} $start$extra'.trim();
    }
    final extra = reason.isNotEmpty ? ' — $reason' : '';
    return '$prefix${context.tr('Servicio suspendido')}$extra';
  }
}

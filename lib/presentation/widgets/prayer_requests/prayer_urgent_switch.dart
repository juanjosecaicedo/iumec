import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "It's urgent" switch: urgent requests notify the church's intercessors right away.
class PrayerUrgentSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PrayerUrgentSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(context.tr('Es urgente'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(context.tr('Avisaremos de inmediato al equipo de intercesores de tu iglesia.')),
      ),
    );
  }
}

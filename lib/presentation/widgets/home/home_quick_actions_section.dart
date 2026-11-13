import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/volunteering_config_provider.dart';
import '../../screens/events/event_list_screen.dart';
import 'home_quick_action_button.dart';
import 'home_section_header.dart';

import '../../../core/l10n/app_strings.dart';
class HomeQuickActionsSection extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;
  const HomeQuickActionsSection({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final volunteeringEnabled =
        context.watch<VolunteeringConfigProvider>().config?.enabled ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(title: context.tr('Acciones Rápidas')),
        Row(
          children: [
            Expanded(
              child: HomeQuickActionButton(
                label: context.tr('Sedes'),
                icon: Icons.home_work_outlined,
                iconColor: const Color(0xFF2A6C00),
                bgColor: const Color(0xFFE8F5E9),
                onTap: () => onNavigateToTab(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: HomeQuickActionButton(
                label: context.tr('Eventos'),
                icon: Icons.calendar_month_outlined,
                iconColor: const Color(0xFFB45309),
                bgColor: const Color(0xFFFEF3C7),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EventListScreen()),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: HomeQuickActionButton(
                label: context.tr('Citas'),
                icon: Icons.access_time_outlined,
                iconColor: const Color(0xFF1D4ED8),
                bgColor: const Color(0xFFEFF6FF),
                onTap: () => onNavigateToTab(3),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ExcludeSemantics(
                child: HomeQuickActionButton(
                  label: volunteeringEnabled ? 'Servir' : 'Registro',
                  icon: volunteeringEnabled
                      ? LucideIcons.heartHandshake
                      : Icons.person_add_alt_outlined,
                  iconColor: const Color(0xFFBE123C),
                  bgColor: const Color(0xFFFFF1F2),
                  onTap: () => onNavigateToTab(volunteeringEnabled ? 5 : 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}

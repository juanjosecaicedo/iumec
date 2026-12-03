import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_organize_provider.dart';
import '../common/worship_badge.dart';
import '../common/worship_responsive.dart';
import 'worship_organize_nav.dart';
import 'worship_organize_section.dart';
import 'worship_organize_sections.dart';
import 'worship_pending_card.dart';
import 'worship_role_text.dart';

/// The organizer panel: what is pending and the rows each organizer may open.
class WorshipOrganizeView extends StatefulWidget {
  const WorshipOrganizeView({super.key});

  @override
  State<WorshipOrganizeView> createState() => _WorshipOrganizeViewState();
}

class _WorshipOrganizeViewState extends State<WorshipOrganizeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _load() : null);
  }

  Future<void> _load() {
    final access = context.read<WorshipAccessProvider>();
    return context.read<WorshipOrganizeProvider>().load(
      canSchedule: access.can(WorshipAbility.schedule),
      canSettings: access.can(WorshipAbility.manageSettings),
    );
  }

  Future<void> _refresh() => Future.wait([
    _load(),
    refreshWorshipOrganizeExtras(context.read<WorshipAccessProvider>()),
  ]);

  Future<void> _openAndRefresh(Future<void> Function() open) async {
    await open();
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final access = context.watch<WorshipAccessProvider>();
    final data = context.watch<WorshipOrganizeProvider>();
    final role = worshipPrimaryRole(access);
    final cs = Theme.of(context).colorScheme;
    return WorshipScaffold(
      appBar: AppBar(
        title: Text(context.tr('Organizar')),
        actions: [
          if (role != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: WorshipBadge(
                context.tr(worshipRoleLabel(role)),
                tone: WorshipTone.positive,
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (data.error != null) ...[
              Text(context.tr(data.error!), style: TextStyle(color: cs.error)),
              const SizedBox(height: 12),
            ],
            if (access.can(WorshipAbility.schedule)) ...[
              WorshipPendingCard(
                pending: data.pending,
                onSchedule: () =>
                    _openAndRefresh(() => openWorshipScheduling(context)),
              ),
              const SizedBox(height: 8),
            ],
            WorshipOrganizeSection(
              label: 'Programación',
              rows: scheduleRows(context, access, data, open: _openAndRefresh),
            ),
            const SizedBox(height: 8),
            WorshipOrganizeSection(
              label: 'Ministerio',
              rows: ministryRows(context, access, data, open: _openAndRefresh),
            ),
          ],
        ),
      ),
    );
  }
}

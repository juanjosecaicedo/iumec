import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/small_groups_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../widgets/small_groups/record_small_group_session_sheet.dart';
import '../widgets/small_groups/small_group_detail_header.dart';
import '../widgets/small_groups/small_group_members_section.dart';

class SmallGroupDetailScreen extends StatefulWidget {
  final int smallGroupId;
  final int memberId;
  const SmallGroupDetailScreen({
    super.key,
    required this.smallGroupId,
    required this.memberId,
  });

  @override
  State<SmallGroupDetailScreen> createState() => _SmallGroupDetailScreenState();
}

class _SmallGroupDetailScreenState extends State<SmallGroupDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SmallGroupsProvider>().loadDetail(
            smallGroupId: widget.smallGroupId,
            memberId: widget.memberId,
          );
    });
  }

  Future<void> _openRecordSession(SmallGroupsProvider p) async {
    final g = p.selected;
    if (g == null) return;
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: p,
        child: RecordSmallGroupSessionSheet(group: g, memberId: widget.memberId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmallGroupsProvider>();
    final g = p.selected;
    return Scaffold(
      appBar: AppBar(title: Text(g?.name ?? context.tr('Célula'))),
      floatingActionButton: g != null && g.isLeader
          ? FloatingActionButton.extended(
              heroTag: 'small_group_session_fab',
              backgroundColor: LuminaFaithDesignSystem.primary,
              foregroundColor: Colors.white,
              onPressed: () => _openRecordSession(p),
              icon: const Icon(Icons.playlist_add_check),
              label: Text(context.tr('Registrar Sesión')),
            )
          : null,
      body: p.detailLoading
          ? const Center(child: CircularProgressIndicator())
          : p.detailError != null || g == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.detailError ?? '',
                  actionLabel: 'Reintentar',
                  onAction: () => p.loadDetail(
                      smallGroupId: widget.smallGroupId, memberId: widget.memberId),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: [
                    SmallGroupDetailHeader(
                      group: g,
                      submitting: p.submitting,
                      onJoin: () => p.join(smallGroupId: g.id, memberId: widget.memberId),
                      onLeave: () => p.leave(smallGroupId: g.id, memberId: widget.memberId),
                    ),
                    SmallGroupMembersSection(
                      group: g,
                      submitting: p.submitting,
                      onApprove: (targetId) => p.approveMember(
                          smallGroupId: g.id,
                          targetMemberId: targetId,
                          memberId: widget.memberId),
                    ),
                  ],
                ),
    );
  }
}

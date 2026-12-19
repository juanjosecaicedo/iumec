import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../domain/entities/prayer_request.dart';
import '../providers/member_session_provider.dart';
import '../providers/prayer_detail_provider.dart';
import '../providers/prayer_requests_provider.dart';
import '../providers/prayer_wall_provider.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/prayer_requests/detail/prayer_detail_actions.dart';
import '../widgets/prayer_requests/detail/prayer_detail_header.dart';
import '../widgets/prayer_requests/detail/prayer_encouragement_composer.dart';
import '../widgets/prayer_requests/detail/prayer_encouragements_section.dart';
import '../widgets/prayer_requests/detail/prayer_owner_actions.dart';
import '../widgets/prayer_requests/detail/prayer_updates_section.dart';
import '../widgets/prayer_requests/mark_answered_sheet.dart';

/// Opens a request with its updates and encouragements.
void openPrayerRequestDetail(BuildContext context, PrayerRequest request) {
  final memberId = context.read<MemberSessionProvider>().profile?.id;
  if (memberId == null) return;
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<PrayerRequestsProvider>()),
        ChangeNotifierProvider.value(value: sl<PrayerWallProvider>()),
        ChangeNotifierProvider(create: (_) => sl<PrayerDetailProvider>()..load(request.id, memberId)),
      ],
      child: PrayerRequestDetailScreen(request: request, memberId: memberId),
    ),
  ));
}

class PrayerRequestDetailScreen extends StatelessWidget {
  final PrayerRequest request;
  final int memberId;

  const PrayerRequestDetailScreen({super.key, required this.request, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<PrayerRequestsProvider>();
    final detail = context.watch<PrayerDetailProvider>();
    final settings = context.watch<PrayerWallProvider>().settings;
    final live = list.findById(request.id) ?? request;
    final actions = PrayerDetailActions(context, live, memberId);
    final canEncourage = settings.encouragementsEnabled && live.isActive;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Petición'))),
      body: SafeArea(
        top: false,
        child: ChallengeReadable(
          child: Column(
            children: [
              Expanded(
                child: detail.loading && detail.encouragements.isEmpty && detail.updates.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          PrayerDetailHeader(
                            request: live,
                            isTogglingPray: list.isToggling(live.id),
                            onTogglePray: () => list.togglePray(id: live.id, memberId: memberId),
                          ),
                          if (live.isOwner && live.isActive)
                            PrayerOwnerActions(
                              busy: detail.posting,
                              onAddUpdate: actions.addUpdate,
                              onMarkAnswered: () => markPrayerAnswered(context, live),
                            ),
                          PrayerUpdatesSection(updates: detail.updates),
                          PrayerEncouragementsSection(items: detail.encouragements),
                        ],
                      ),
              ),
              if (canEncourage)
                PrayerEncouragementComposer(
                  maxLength: settings.encouragementMaxLength,
                  sending: detail.posting,
                  onSend: actions.sendEncouragement,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

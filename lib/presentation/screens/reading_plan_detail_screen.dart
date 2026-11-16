import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/reading_plans_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../widgets/reading_plans/reading_plan_day_tile.dart';
import '../widgets/reading_plans/reading_plan_detail_header.dart';
import 'reading_plan_day_reader_screen.dart';

class ReadingPlanDetailScreen extends StatefulWidget {
  final int readingPlanId;
  final int memberId;
  const ReadingPlanDetailScreen({
    super.key,
    required this.readingPlanId,
    required this.memberId,
  });

  @override
  State<ReadingPlanDetailScreen> createState() =>
      _ReadingPlanDetailScreenState();
}

class _ReadingPlanDetailScreenState extends State<ReadingPlanDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReadingPlansProvider>().loadDetail(
            readingPlanId: widget.readingPlanId,
            memberId: widget.memberId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReadingPlansProvider>();
    final plan = p.selected;
    return Scaffold(
      appBar: AppBar(title: Text(plan?.title ?? context.tr('Plan de Lectura'))),
      body: p.detailLoading
          ? const Center(child: CircularProgressIndicator())
          : p.detailError != null || plan == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.detailError ?? '',
                  actionLabel: 'Reintentar',
                  onAction: () => p.loadDetail(
                    readingPlanId: widget.readingPlanId,
                    memberId: widget.memberId,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ReadingPlanDetailHeader(
                      plan: plan,
                      submitting: p.submitting,
                      onStart: () => p.startPlan(
                        readingPlanId: plan.id,
                        memberId: widget.memberId,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('Lecturas Diarias'),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    for (final d in plan.days)
                      ReadingPlanDayTile(
                        day: d,
                        isCompleted: plan.completedDayIds.contains(d.id),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(
                              value: p,
                              child: ReadingPlanDayReaderScreen(
                                plan: plan,
                                day: d,
                                memberId: widget.memberId,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/worship_plan_provider.dart';
import '../../widgets/worship/plan/plan_detail_view.dart';

/// The detail of one plan: team, setlist and chat.
class WorshipPlanDetailScreen extends StatefulWidget {
  final int planId;

  /// Only tests pass one; the app uses the registered provider.
  final WorshipPlanProvider? provider;

  const WorshipPlanDetailScreen({
    super.key,
    required this.planId,
    this.provider,
  });

  @override
  State<WorshipPlanDetailScreen> createState() =>
      _WorshipPlanDetailScreenState();
}

class _WorshipPlanDetailScreenState extends State<WorshipPlanDetailScreen> {
  late final WorshipPlanProvider _provider =
      widget.provider ?? sl<WorshipPlanProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load(widget.planId);
    });
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: _provider,
    child: PlanDetailView(planId: widget.planId),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/worship_next_service_provider.dart';
import '../../screens/worship/worship_plan_detail_screen.dart';
import 'home_next_service_card.dart';

/// Loads the member's next worship service and shows its card.
class HomeNextServiceSection extends StatefulWidget {
  final int memberId;
  final WorshipNextServiceProvider? provider;

  const HomeNextServiceSection({
    super.key,
    required this.memberId,
    this.provider,
  });

  @override
  State<HomeNextServiceSection> createState() => _HomeNextServiceSectionState();
}

class _HomeNextServiceSectionState extends State<HomeNextServiceSection> {
  late final WorshipNextServiceProvider _provider =
      widget.provider ?? sl<WorshipNextServiceProvider>();

  @override
  void initState() {
    super.initState();
    _scheduleLoad();
  }

  @override
  void didUpdateWidget(HomeNextServiceSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.memberId != oldWidget.memberId) {
      _scheduleLoad(force: true);
    }
  }

  void _scheduleLoad({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.load(force: force);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: HomeNextServiceCard(
        onOpen: (a) async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorshipPlanDetailScreen(planId: a.planId),
            ),
          );
          if (mounted) _provider.load(force: true);
        },
      ),
    );
  }
}

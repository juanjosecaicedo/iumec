import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';
import '../widgets/home/home_body.dart';
import '../widgets/home/home_refresh_helper.dart';
import '../widgets/home/home_session_sync.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  const HomeScreen({super.key, required this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAdminMetrics = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) loadHomeData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return HomeSessionSync(
      child: RefreshIndicator(
        onRefresh: () => loadHomeData(context, refresh: true),
        color: LuminaFaithDesignSystem.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 12),
          child: HomeBody(
            onNavigateToTab: widget.onNavigateToTab,
            showAdminMetrics: _showAdminMetrics,
            onToggleAdminMetrics: () =>
                setState(() => _showAdminMetrics = !_showAdminMetrics),
          ),
        ),
      ),
    );
  }
}

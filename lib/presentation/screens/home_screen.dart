import 'package:material_ui/material_ui.dart';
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
        color: Theme.of(context).colorScheme.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Room for the floating bottom bar, which the content scrolls behind.
          padding: EdgeInsets.only(bottom: 12 + MediaQuery.paddingOf(context).bottom),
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

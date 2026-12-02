import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_access_provider.dart';
import '../../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../../widgets/worship/worship_bottom_nav.dart';
import '../../widgets/worship/worship_silent_refresh.dart';
import '../../widgets/worship/worship_tabs.dart';

/// The ministry's home: loads what the member may do, then shows its tabs.
class WorshipHomeScreen extends StatefulWidget {
  const WorshipHomeScreen({super.key});

  @override
  State<WorshipHomeScreen> createState() => _WorshipHomeScreenState();
}

class _WorshipHomeScreenState extends State<WorshipHomeScreen> {
  int _index = 0;
  final _visited = <int>{0};
  late final _refresh = WorshipSilentRefresh(() async {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    final access = context.read<WorshipAccessProvider>();
    if (access.access?.hasAccess != true) return;
    await refreshWorshipTab(_index, access);
  });

  @override
  void initState() {
    super.initState();
    _refresh.start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipAccessProvider>().load();
    });
  }

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipAccessProvider>();
    if (p.access == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Alabanza'))),
        body: p.error != null
            ? PrayerEmptyOrErrorView(
                icon: Icons.error_outline,
                title: context.tr('No se pudo cargar'),
                subtitle: context.tr(p.error!),
                actionLabel: 'Reintentar',
                onAction: p.load,
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (!p.access!.hasAccess) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Alabanza'))),
        body: PrayerEmptyOrErrorView(
          icon: Icons.music_off_outlined,
          title: context.tr('Aún no formas parte de alabanza'),
          subtitle: context.tr(
            'Cuando te sumen a un grupo de alabanza, tu agenda aparecerá aquí.',
          ),
        ),
      );
    }
    final tabs = buildWorshipTabs(isOrganizer: p.isOrganizer);
    final index = _index.clamp(0, tabs.length - 1);
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          for (var i = 0; i < tabs.length; i++)
            _visited.contains(i)
                ? tabs[i].builder(context)
                : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: WorshipBottomNav(
        tabs: tabs,
        currentIndex: index,
        onTap: (i) => setState(() {
          _index = i;
          _visited.add(i);
        }),
      ),
    );
  }
}

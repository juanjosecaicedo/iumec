import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/testimonies_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../widgets/testimonies/create_testimony_sheet.dart';
import '../widgets/testimonies/testimony_card.dart';

class TestimoniesScreen extends StatefulWidget {
  const TestimoniesScreen({super.key});

  @override
  State<TestimoniesScreen> createState() => _TestimoniesScreenState();
}

class _TestimoniesScreenState extends State<TestimoniesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = context.read<MemberSessionProvider>().profile!.id;
      context.read<TestimoniesProvider>()
        ..loadWall(id)
        ..loadMine(id);
    });
  }

  Future<void> _openCreate(TestimoniesProvider p, int memberId) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: p,
        child: CreateTestimonySheet(memberId: memberId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<TestimoniesProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Testimonios')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Muro')),
              Tab(text: context.tr('Mis Testimonios')),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'testimonies_fab',
          backgroundColor: LuminaFaithDesignSystem.primary,
          foregroundColor: Colors.white,
          onPressed: () => _openCreate(p, memberId),
          icon: const Icon(Icons.add),
          label: Text(context.tr('Compartir')),
        ),
        body: TabBarView(
          children: [
            _buildTab(context, p, p.wallLoading, p.wallError, p.wall, memberId),
            _buildTab(context, p, p.mineLoading, p.mineError, p.mine, memberId),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, TestimoniesProvider p, bool loading,
      String? err, List items, int memberId) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (err != null) {
      return PrayerEmptyOrErrorView(
          icon: Icons.error_outline,
          title: context.tr('No se pudo cargar'),
          subtitle: err);
    }
    if (items.isEmpty) {
      return PrayerEmptyOrErrorView(
          icon: Icons.auto_awesome_outlined,
          title: context.tr('Sin testimonios aún'),
          subtitle: context.tr('Comparte lo que Dios ha hecho en tu vida.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: items.length,
      itemBuilder: (_, idx) => TestimonyCard(
        testimony: items[idx],
        onEncourage: () =>
            p.toggleEncourage(testimonyId: items[idx].id, memberId: memberId),
      ),
    );
  }
}

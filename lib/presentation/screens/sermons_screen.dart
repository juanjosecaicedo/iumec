import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/sermons_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../widgets/sermons/sermon_card.dart';
import 'sermon_detail_screen.dart';

class SermonsScreen extends StatefulWidget {
  const SermonsScreen({super.key});

  @override
  State<SermonsScreen> createState() => _SermonsScreenState();
}

class _SermonsScreenState extends State<SermonsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<SermonsProvider>().load(memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<SermonsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Prédicas'))),
      body: Column(
        children: [
          if (p.series.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(context.tr('Todas')),
                    selected: p.selectedSeriesId == null,
                    onSelected: (_) => p.load(memberId, seriesId: null),
                  ),
                  const SizedBox(width: 8),
                  for (final s in p.series) ...[
                    ChoiceChip(
                      label: Text(s.title),
                      selected: p.selectedSeriesId == s.id,
                      onSelected: (_) => p.load(memberId, seriesId: s.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          Expanded(
            child: p.loading
                ? const Center(child: CircularProgressIndicator())
                : p.error != null
                    ? PrayerEmptyOrErrorView(
                        icon: Icons.error_outline,
                        title: context.tr('No se pudo cargar'),
                        subtitle: p.error!,
                        actionLabel: 'Reintentar',
                        onAction: () => p.load(memberId, seriesId: p.selectedSeriesId),
                      )
                    : p.sermons.isEmpty
                        ? PrayerEmptyOrErrorView(
                            icon: Icons.mic_none_outlined,
                            title: context.tr('No hay prédicas disponibles'),
                            subtitle: context.tr('Pronto publicaremos nuevas enseñanzas.'),
                          )
                        : RefreshIndicator(
                            color: LuminaFaithDesignSystem.primary,
                            onRefresh: () => p.load(memberId, seriesId: p.selectedSeriesId),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: p.sermons.length,
                              itemBuilder: (ctx, idx) => SermonCard(
                                sermon: p.sermons[idx],
                                onTap: () => Navigator.push(
                                  ctx,
                                  MaterialPageRoute(
                                    builder: (_) => ChangeNotifierProvider.value(
                                      value: p,
                                      child: SermonDetailScreen(
                                        sermonId: p.sermons[idx].id,
                                        memberId: memberId,
                                      ),
                                    ),
                                  ),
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

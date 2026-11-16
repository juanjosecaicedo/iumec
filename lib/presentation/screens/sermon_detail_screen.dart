import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../design_system.dart';
import '../providers/sermons_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class SermonDetailScreen extends StatefulWidget {
  final int sermonId;
  final int memberId;
  const SermonDetailScreen({
    super.key,
    required this.sermonId,
    required this.memberId,
  });

  @override
  State<SermonDetailScreen> createState() => _SermonDetailScreenState();
}

class _SermonDetailScreenState extends State<SermonDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SermonsProvider>().loadDetail(
            sermonId: widget.sermonId,
            memberId: widget.memberId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SermonsProvider>();
    final s = p.selectedSermon;
    return Scaffold(
      appBar: AppBar(title: Text(s?.title ?? context.tr('Prédica'))),
      body: p.detailLoading
          ? const Center(child: CircularProgressIndicator())
          : p.detailError != null || s == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.detailError ?? '',
                  actionLabel: 'Reintentar',
                  onAction: () => p.loadDetail(
                      sermonId: widget.sermonId, memberId: widget.memberId),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(s.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(s.speakerName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: LuminaFaithDesignSystem.primary)),
                    if (s.scriptureReference?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 4),
                      Text(s.scriptureReference!),
                    ],
                    if (s.description?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 14),
                      Text(s.description!,
                          style: const TextStyle(fontSize: 14.5, height: 1.5)),
                    ],
                    const SizedBox(height: 16),
                    if (s.videoUrl?.isNotEmpty ?? false)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: LuminaFaithDesignSystem.primary),
                        onPressed: () => openExternalUrl(s.videoUrl),
                        icon: const Icon(Icons.play_circle_outline),
                        label: Text(context.tr('Ver Video')),
                      ),
                    if (s.audioUrl?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => openExternalUrl(s.audioUrl),
                        icon: const Icon(Icons.headphones_outlined),
                        label: Text(context.tr('Escuchar Audio')),
                      ),
                    ],
                    if (s.studyGuideUrl?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => openExternalUrl(s.studyGuideUrl),
                        icon: const Icon(Icons.description_outlined),
                        label: Text(context.tr('Guía de Estudio')),
                      ),
                    ],
                  ],
                ),
    );
  }
}

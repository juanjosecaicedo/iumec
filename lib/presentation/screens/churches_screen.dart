import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
import '../../domain/entities/church_social_links.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';

class ChurchesScreen extends StatefulWidget {
  const ChurchesScreen({super.key});

  @override
  State<ChurchesScreen> createState() => _ChurchesScreenState();
}

class _ChurchesScreenState extends State<ChurchesScreen> {
  late final ChurchSelectorProvider _provider;
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>());
    _scrollCtrl.addListener(_onScroll);
    _provider.initialize();
  }

  @override
  void dispose() {
    _provider.dispose();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      _provider.loadMore();
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider.search(query);
    });
  }

  Future<void> _onRefresh() => _provider.initialize();

  @override
  Widget build(BuildContext context) {
    final double margin = LuminaFaithDesignSystem.getPageMargin(context);

    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final provider = _provider;
        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Header ────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    LuminaFaithDesignSystem.spaceLg,
                    margin,
                    LuminaFaithDesignSystem.spaceSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comunidad',
                        style: LuminaFaithDesignSystem.labelMd.copyWith(
                          color: LuminaFaithDesignSystem.primary,
                        ),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                      Text(
                        'Nuestras Iglesias',
                        style: LuminaFaithDesignSystem.headlineLg,
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                      Text(
                        'Encuentra una casa de oración cerca de ti. Cada uno de nuestros templos y misiones está listo para darte la bienvenida.',
                        style: LuminaFaithDesignSystem.bodyLg,
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          labelText: 'Buscar iglesia, ciudad o tipo',
                          hintText: 'Ej. Central, Bogotá, Congregación...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                    ],
                  ),
                ),
              ),

              // ── Loading (first page) ──────────────────────────────────────
              if (provider.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              // ── Error (no data) ───────────────────────────────────────────
              else if (provider.error != null && provider.churches.isEmpty)
                SliverFillRemaining(
                  child: _ErrorState(
                    message: provider.error!,
                    onRetry: provider.retry,
                  ),
                )
              // ── Empty ─────────────────────────────────────────────────────
              else if (provider.churches.isEmpty)
                SliverFillRemaining(
                  child: _EmptyState(hasQuery: _searchCtrl.text.isNotEmpty),
                )
              // ── Church cards ──────────────────────────────────────────────
              else ...[
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  sliver: SliverList.separated(
                    itemCount: provider.churches.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                    itemBuilder: (_, i) =>
                        _ChurchCard(church: provider.churches[i]),
                  ),
                ),

                // ── Load-more indicator ───────────────────────────────────
                SliverToBoxAdapter(
                  child: provider.isLoadingMore
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : provider.error != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: LuminaFaithDesignSystem.error,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  provider.error!,
                                  style: LuminaFaithDesignSystem.bodySm
                                      .copyWith(
                                        color: LuminaFaithDesignSystem.error,
                                      ),
                                ),
                              ),
                              TextButton(
                                onPressed: provider.retry,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        )
                      : !provider.hasMore
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'Has visto todas las iglesias',
                              style: LuminaFaithDesignSystem.bodySm.copyWith(
                                color: LuminaFaithDesignSystem.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ─── Error / Empty states ──────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  const _EmptyState({required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery
                  ? 'No se encontraron iglesias'
                  : 'No hay iglesias disponibles',
              style: LuminaFaithDesignSystem.bodyLg.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              Text(
                'Intenta buscar con otros términos.',
                style: LuminaFaithDesignSystem.bodySm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Church card ───────────────────────────────────────────────────────────────

class _ChurchCard extends StatelessWidget {
  final Church church;
  const _ChurchCard({required this.church});

  Color _parseColor() {
    try {
      final hex = church.color?.replaceAll('#', '') ?? '2A6C00';
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return LuminaFaithDesignSystem.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor();
    return Card(
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            child: Container(width: 5, color: color),
          ),
          Padding(
            padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        church.name,
                        style: LuminaFaithDesignSystem.headlineSm,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _TypeChip(label: church.typeLabel, color: color),
                  ],
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                if (church.city != null || church.state != null)
                  _InfoRow(
                    icon: Icons.location_city_outlined,
                    text: [
                      church.city,
                      church.state,
                    ].whereType<String>().join(', '),
                    iconColor: LuminaFaithDesignSystem.primary,
                  ),
                if (church.address != null) ...[
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: church.address!,
                    iconColor: LuminaFaithDesignSystem.secondary,
                  ),
                ],
                if (church.email != null) ...[
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.mail_outline,
                    text: church.email!,
                    iconColor: LuminaFaithDesignSystem.secondary,
                  ),
                ],
                if (church.services.isNotEmpty) ...[
                  const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                  _ServicesSection(services: church.services),
                ],
                if (church.socialLinks.hasAny) ...[
                  const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                  _SocialLinksRow(links: church.socialLinks),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TypeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label.toUpperCase(),
        style: LuminaFaithDesignSystem.bodySm.copyWith(
          color: color,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ServicesSection extends StatelessWidget {
  final List<ChurchService> services;
  const _ServicesSection({required this.services});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Servicios',
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            color: LuminaFaithDesignSystem.primary,
          ),
        ),
        const SizedBox(height: 6),
        ...services.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_outlined,
                  size: 15,
                  color: LuminaFaithDesignSystem.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${s.dayName} · ${s.timeRange}  —  ${s.name}',
                    style: LuminaFaithDesignSystem.bodySm,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SocialLinksRow extends StatelessWidget {
  final ChurchSocialLinks links;
  const _SocialLinksRow({required this.links});

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final entries = <(IconData, String)>[
      if (links.websiteUrl != null) (Icons.language, links.websiteUrl!),
      if (links.facebookUrl != null) (Icons.facebook, links.facebookUrl!),
      if (links.instagramUrl != null)
        (Icons.camera_alt_outlined, links.instagramUrl!),
      if (links.tiktokUrl != null) (Icons.music_note, links.tiktokUrl!),
      if (links.youtubeUrl != null)
        (Icons.play_circle_outline, links.youtubeUrl!),
    ];

    return Row(
      children: entries
          .map(
            (e) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
                onTap: () => _open(e.$2),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: LuminaFaithDesignSystem.primary.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    e.$1,
                    size: 16,
                    color: LuminaFaithDesignSystem.primary,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  const _InfoRow({
    required this.icon,
    required this.text,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: LuminaFaithDesignSystem.bodyMd)),
      ],
    );
  }
}

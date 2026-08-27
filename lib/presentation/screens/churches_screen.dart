import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/di/injection.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
import '../../domain/entities/church_social_links.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';
import 'church/church_detail_screen.dart';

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
                        decoration: LuminaFaithDesignSystem.fieldDecoration(
                          label: 'Buscar iglesia, ciudad o tipo',
                          hint: 'Ej. Central, Bogotá, Congregación...',
                          icon: Icons.search,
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_outlined,
                size: 32,
                color: LuminaFaithDesignSystem.secondary,
              ),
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
              icon: const Icon(Icons.refresh, size: 18),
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                size: 32,
                color: LuminaFaithDesignSystem.secondary,
              ),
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

  String get _initial =>
      church.name.trim().isNotEmpty ? church.name.trim()[0].toUpperCase() : '?';

  @override
  Widget build(BuildContext context) {
    final color = _parseColor();
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChurchDetailScreen(church: church),
        ),
      ),
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
          border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Colored header: avatar + name + type chip ──────────────────
            Container(
              padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.14),
                    color.withValues(alpha: 0.03),
                  ],
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      _initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          church.name,
                          style: LuminaFaithDesignSystem.headlineSm.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        _TypeChip(label: church.typeLabel, color: color),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Body: details, services, social links ───────────────────────
            Padding(
              padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (church.city != null || church.state != null)
                    _InfoRow(
                      icon: Icons.location_city_outlined,
                      text: [
                        church.city,
                        church.state,
                      ].whereType<String>().join(', '),
                      iconColor: color,
                    ),
                  if (church.address != null) ...[
                    const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: church.address!,
                      iconColor: LuminaFaithDesignSystem.secondary,
                    ),
                  ],
                  if (church.email != null) ...[
                    const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
                    _InfoRow(
                      icon: Icons.mail_outline,
                      text: church.email!,
                      iconColor: LuminaFaithDesignSystem.secondary,
                    ),
                  ],
                  if (church.services.isNotEmpty) ...[
                    const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                    Divider(
                      height: 1,
                      color: LuminaFaithDesignSystem.cardBorderColor,
                    ),
                    const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                    _ServicesSection(
                      services: church.services,
                      accentColor: color,
                    ),
                  ],
                  if (church.socialLinks.hasAny) ...[
                    const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                    _SocialLinksRow(
                      links: church.socialLinks,
                      accentColor: color,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label.toUpperCase(),
        style: LuminaFaithDesignSystem.bodySm.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ServicesSection extends StatelessWidget {
  final List<ChurchService> services;
  final Color accentColor;
  const _ServicesSection({required this.services, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 14,
              color: LuminaFaithDesignSystem.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Servicios',
              style: LuminaFaithDesignSystem.labelMd.copyWith(
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...services.map(
          (s) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusDefault,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusFull,
                    ),
                  ),
                  child: Text(
                    s.dayName,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${s.timeRange}  —  ${s.name}',
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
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
  final Color accentColor;
  const _SocialLinksRow({required this.links, required this.accentColor});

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
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
                onTap: () => openExternalUrl(e.$2),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(24),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(e.$1, size: 16, color: accentColor),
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
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusSm,
            ),
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text, style: LuminaFaithDesignSystem.bodyMd),
          ),
        ),
      ],
    );
  }
}

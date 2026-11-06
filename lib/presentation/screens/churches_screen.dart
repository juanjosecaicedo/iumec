import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/di/injection.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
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
                    LuminaFaithDesignSystem.spaceMd,
                    margin,
                    LuminaFaithDesignSystem.spaceSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nuestras Sedes',
                                style: LuminaFaithDesignSystem.headlineMd.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Encuentra una casa de oración cerca de ti',
                                style: LuminaFaithDesignSystem.bodySm.copyWith(
                                  color: const Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Text(
                              '${provider.churches.length} Sedes',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          style: const TextStyle(fontSize: 12.5),
                          decoration: InputDecoration(
                            hintText: 'Buscar por ciudad, barrio o nombre...',
                            hintStyle: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: Color(0xFF94A3B8),
                            ),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 16),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      _onSearchChanged('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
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
                    separatorBuilder: (_, _) =>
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

// ─── Church card (Aligned with mobile_ui_ux_design_proposal.html) ─────────────

class _ChurchCard extends StatelessWidget {
  final Church church;
  const _ChurchCard({required this.church});

  Color _parseColor() {
    try {
      final hex = church.color?.replaceAll('#', '') ?? '2A6C00';
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF2A6C00);
    }
  }

  static String _churchAbbr(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2) {
      final first = words[0][0];
      final second = words[1][0];
      final third = words.length >= 3 ? words[2][0] : (words[1].length > 1 ? words[1][1] : '');
      return '$first$second$third'.toUpperCase();
    }
    return name.length >= 3 ? name.substring(0, 3).toUpperCase() : name.toUpperCase();
  }

  static String _formatTimeStr(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  static List<String> _groupServices(List<ChurchService> services) {
    if (services.isEmpty) return [];
    final Map<int, List<ChurchService>> byDay = {};
    for (final s in services) {
      byDay.putIfAbsent(s.day, () => []).add(s);
    }
    final sortedDays = byDay.keys.toList()..sort();
    final List<String> chips = [];
    for (final day in sortedDays) {
      final list = byDay[day]!;
      final dayName = list.first.dayName;
      final times = list.map((s) => _formatTimeStr(s.startTime)).join(' y ');
      final note = list.any((s) => s.name.toLowerCase().contains('oración'))
          ? ' (Oración)'
          : '';
      chips.add('$dayName: $times$note');
    }
    return chips;
  }

  static void _openDirections(Church church) {
    String query;
    if (church.latitude != null &&
        church.longitude != null &&
        church.latitude!.trim().isNotEmpty &&
        church.longitude!.trim().isNotEmpty) {
      query = '${church.latitude},${church.longitude}';
    } else if (church.address != null && church.address!.trim().isNotEmpty) {
      query = '${church.address}, ${church.city ?? ''}, Colombia';
    } else {
      query = '${church.name}, ${church.city ?? 'Colombia'}';
    }
    final url =
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
    openExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor();
    final addressText = [
      church.address,
      church.city,
    ].where((s) => s != null && s.trim().isNotEmpty).join(', ');
    final serviceChips = _groupServices(church.services);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChurchDetailScreen(church: church)),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Row: Code/Logo + Name & Location ───────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: church.logoUrl != null && church.logoUrl!.isNotEmpty
                      ? Image.network(
                          church.logoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Text(
                              _churchAbbr(church.name),
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            _churchAbbr(church.name),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              church.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              addressText.isNotEmpty
                                  ? addressText
                                  : (church.state ?? 'Sede Oficial IUMEC'),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Cultos y Reuniones ──────────────────────────────────────────
            const Text(
              'CULTOS Y REUNIONES:',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),

            if (serviceChips.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: serviceChips.asMap().entries.map((entry) {
                  final index = entry.key;
                  final text = entry.value;
                  final isPrimary = index == 0 || text.toLowerCase().contains('domingo');
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPrimary
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isPrimary
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                        color: isPrimary
                            ? const Color(0xFF065F46)
                            : const Color(0xFF334155),
                      ),
                    ),
                  );
                }).toList(),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'Horarios a consultar en sede',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),

            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),

            // ── Bottom Row: Pastor/Staff + "Cómo llegar" button ─────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2E8F0),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'P',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        church.email ?? church.city ?? 'Pastorado IUMEC',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => _openDirections(church),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4DB806),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4DB806).withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.directions_outlined,
                          size: 13,
                          color: Color(0xFF082100),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Cómo llegar',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF082100),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

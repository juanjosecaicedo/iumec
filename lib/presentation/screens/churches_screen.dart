import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
import '../providers/churches_provider.dart';

class ChurchesScreen extends StatefulWidget {
  const ChurchesScreen({super.key});

  @override
  State<ChurchesScreen> createState() => _ChurchesScreenState();
}

class _ChurchesScreenState extends State<ChurchesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ChurchesProvider>();
      if (provider.churches.isEmpty && !provider.loading) {
        provider.loadChurches();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<ChurchesProvider>();

    final filtered = provider.churches.where((c) {
      final q = _searchQuery;
      return c.name.toLowerCase().contains(q) ||
          (c.city?.toLowerCase().contains(q) ?? false) ||
          (c.state?.toLowerCase().contains(q) ?? false) ||
          (c.address?.toLowerCase().contains(q) ?? false) ||
          c.typeLabel.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: margin,
            vertical: LuminaFaithDesignSystem.spaceLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Comunidad',
                style: LuminaFaithDesignSystem.labelMd
                    .copyWith(color: LuminaFaithDesignSystem.primary),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text('Nuestras Iglesias',
                  style: LuminaFaithDesignSystem.headlineLg),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'Encuentra una casa de oración cerca de ti. Cada uno de nuestros templos y misiones está listo para darte la bienvenida.',
                style: LuminaFaithDesignSystem.bodyLg,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
              TextField(
                controller: _searchController,
                onChanged: (val) =>
                    setState(() => _searchQuery = val.trim().toLowerCase()),
                decoration: const InputDecoration(
                  labelText: 'Buscar iglesia, ciudad o tipo',
                  hintText: 'Ej. Central, Bogotá, Congregación...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
              if (provider.loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (provider.error != null)
                _ErrorState(
                  message: provider.error!,
                  onRetry: () => context.read<ChurchesProvider>().loadChurches(),
                )
              else if (filtered.isEmpty)
                _EmptyState(hasQuery: _searchQuery.isNotEmpty)
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                  itemBuilder: (context, index) =>
                      _ChurchCard(church: filtered[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Icon(Icons.wifi_off_outlined,
                size: 48, color: LuminaFaithDesignSystem.secondary),
            const SizedBox(height: 16),
            Text(message,
                style: LuminaFaithDesignSystem.bodyMd,
                textAlign: TextAlign.center),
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
          children: [
            const Icon(Icons.location_off_outlined,
                size: 48, color: LuminaFaithDesignSystem.secondary),
            const SizedBox(height: 16),
            Text(
              hasQuery
                  ? 'No se encontraron iglesias'
                  : 'No hay iglesias disponibles',
              style: LuminaFaithDesignSystem.bodyLg
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              Text('Intenta buscar con otros términos.',
                  style: LuminaFaithDesignSystem.bodySm),
            ],
          ],
        ),
      ),
    );
  }
}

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
                      child: Text(church.name,
                          style: LuminaFaithDesignSystem.headlineSm),
                    ),
                    const SizedBox(width: 8),
                    _TypeChip(label: church.typeLabel, color: color),
                  ],
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                if (church.city != null || church.state != null)
                  _InfoRow(
                    icon: Icons.location_city_outlined,
                    text: [church.city, church.state]
                        .whereType<String>()
                        .join(', '),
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
        borderRadius:
            BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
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
          style: LuminaFaithDesignSystem.bodySm
              .copyWith(color: LuminaFaithDesignSystem.primary),
        ),
        const SizedBox(height: 6),
        ...services.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                const Icon(Icons.access_time_outlined,
                    size: 15, color: LuminaFaithDesignSystem.secondary),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  const _InfoRow(
      {required this.icon, required this.text, required this.iconColor});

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

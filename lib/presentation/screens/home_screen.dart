import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../design_system.dart';
import '../../domain/entities/app_config.dart';
import '../providers/app_config_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/statistics_provider.dart';
import '../providers/volunteering_config_provider.dart';
import '../widgets/member_growth_chart.dart';
import 'events/event_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  const HomeScreen({super.key, required this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _fundraisingProgress = 0.75;
  bool _statsRequestedForSession = false;

  void _addDonation() {
    setState(() {
      if (_fundraisingProgress < 1.0) {
        _fundraisingProgress = (_fundraisingProgress + 0.05).clamp(0.0, 1.0);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '¡Gracias por tu apoyo! Progreso de la misión actualizado.',
          style: LuminaFaithDesignSystem.bodySm.copyWith(color: Colors.white),
        ),
        backgroundColor: LuminaFaithDesignSystem.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalMargin = LuminaFaithDesignSystem.getPageMargin(
      context,
    );
    final bool isDesktop = MediaQuery.of(context).size.width > 800;
    final auth = context.watch<AuthProvider>();
    final stats = context.watch<StatisticsProvider>();
    final appConfig = context.watch<AppConfigProvider>().config;
    final volunteeringEnabled =
        context.watch<VolunteeringConfigProvider>().config?.enabled ?? false;

    if (auth.isAuthenticated) {
      if (!_statsRequestedForSession) {
        _statsRequestedForSession = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.read<StatisticsProvider>().load();
        });
      }
    } else {
      _statsRequestedForSession = false;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroBanner(),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalMargin,
              vertical: LuminaFaithDesignSystem.spaceLg,
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (auth.isAuthenticated) ...[
                              _sectionTitle('Estadísticas'),
                              _buildMemberStatsSection(stats),
                              const SizedBox(
                                height: LuminaFaithDesignSystem.spaceLg,
                              ),
                            ],
                            _sectionTitle('Acciones Rápidas'),
                            _buildQuickActions(appConfig, volunteeringEnabled),
                            const SizedBox(
                              height: LuminaFaithDesignSystem.spaceLg,
                            ),
                            _sectionTitle('Último Mensaje'),
                            _buildLatestSermon(),
                          ],
                        ),
                      ),
                      const SizedBox(
                        width: LuminaFaithDesignSystem.spaceGutter,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /*_sectionTitle('Proyecto de Misión'),
                            _b  uildMissionProjectCard(),*/
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (auth.isAuthenticated) ...[
                        _sectionTitle('Estadísticas'),
                        _buildMemberStatsSection(stats),
                        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                      ],
                      _sectionTitle('Acciones Rápidas'),
                      _buildQuickActions(appConfig, volunteeringEnabled),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                      /* _sectionTitle('Último Mensaje'),
                      _buildLatestSermon(),
                     const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                      _sectionTitle('Proyecto de Misión'),
                      _buildMissionProjectCard(),*/
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberStatsSection(StatisticsProvider stats) {
    if (stats.status == StatisticsStatus.loading && stats.statistics == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          vertical: LuminaFaithDesignSystem.spaceMd,
        ),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (stats.status == StatisticsStatus.error && stats.statistics == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: LuminaFaithDesignSystem.error,
              ),
              const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
              Expanded(
                child: Text(
                  stats.errorMessage ??
                      'No se pudieron cargar las estadísticas.',
                  style: LuminaFaithDesignSystem.bodySm,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final data = stats.statistics;
    if (data == null) return const SizedBox.shrink();

    final isPositiveGrowth = data.growthPercentage >= 0;
    final growthSign = isPositiveGrowth ? '+' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.groups_outlined,
                  label: 'Miembros totales',
                  value: data.totalMembers.toString(),
                ),
              ),
              const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
              Expanded(
                child: _statCard(
                  icon: Icons.person_add_alt_outlined,
                  label: 'Nuevos este mes',
                  value: data.totalMembersCurrentMonth.toString(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.history_outlined,
                  label: 'Mes anterior',
                  value: data.totalMembersPreviousMonth.toString(),
                ),
              ),
              const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
              Expanded(
                child: _statCard(
                  icon: isPositiveGrowth
                      ? Icons.trending_up
                      : Icons.trending_down,
                  label: 'Crecimiento',
                  value:
                      '$growthSign${data.growthPercentage.toStringAsFixed(0)}%',
                  accentColor: isPositiveGrowth
                      ? LuminaFaithDesignSystem.primary
                      : LuminaFaithDesignSystem.error,
                  accentBg: isPositiveGrowth
                      ? LuminaFaithDesignSystem.primaryContainer.withValues(
                          alpha: 0.14,
                        )
                      : LuminaFaithDesignSystem.errorContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Crecimiento de miembros',
                  style: LuminaFaithDesignSystem.bodyLg.copyWith(
                    fontWeight: FontWeight.bold,
                    color: LuminaFaithDesignSystem.onBackground,
                  ),
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                MemberGrowthChart(data: data.chartData),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    Color? accentColor,
    Color? accentBg,
  }) {
    final color = accentColor ?? LuminaFaithDesignSystem.primary;
    final bg =
        accentBg ??
        LuminaFaithDesignSystem.primaryContainer.withValues(alpha: 0.1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusDefault,
                ),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: LuminaFaithDesignSystem.headlineMd.copyWith(
                fontWeight: FontWeight.bold,
                color: accentColor ?? LuminaFaithDesignSystem.onBackground,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
    child: Text(
      title,
      style: LuminaFaithDesignSystem.headlineSm.copyWith(
        fontWeight: FontWeight.bold,
        color: LuminaFaithDesignSystem.onBackground,
      ),
    ),
  );

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/forest_sunset_2.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.1),
              Colors.black.withValues(alpha: 0.7),
            ],
          ),
        ),
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF164100).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusSm,
                ),
              ),
              child: Text(
                'BIENVENIDOS',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bienvenidos a Casa',
              style: LuminaFaithDesignSystem.headlineLg.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '+Palabra +Fe +Acción',
              style: LuminaFaithDesignSystem.bodyLg.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 140,
              height: 38,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                  foregroundColor: const Color(0xFF082100),
                  minimumSize: const Size(140, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusDefault,
                    ),
                  ),
                ),
                onPressed: () => widget.onNavigateToTab(2),
                child: const Text(
                  'Únete hoy',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(AppConfig? appConfig, bool volunteeringEnabled) {
    void openOrNotify(String? url) {
      if (url == null || url.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Proximamente...')));
        return;
      }
      openExternalUrl(url);
    }

    return Column(
      children: [
        _actionCard(
          icon: Icons.language,
          title: 'Sitio Web',
          subtitle: 'Visita nuestro sitio web para más información.',
          onTap: () => openOrNotify(appConfig?.websiteUrl),
        ),

        if (volunteeringEnabled) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          _actionCard(
            icon: LucideIcons.heartHandshake,
            title: 'Voluntariado',
            subtitle: 'Descubre oportunidades para servir y vincúlate.',
            onTap: () => widget.onNavigateToTab(5),
          ),
        ],

        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),

        Row(
          children: [
            Expanded(
              child: _actionCard(
                icon: Icons.facebook_outlined,
                title: 'Facebook',
                subtitle: '',

                iconColor: Colors.blue,
                decorationColor: Colors.blue[50],
                onTap: () => openOrNotify(appConfig?.facebookUrl),
              ),
            ),
            const SizedBox(width: LuminaFaithDesignSystem.spaceSm),
            Expanded(
              child: _actionCard(
                icon: Icons.play_circle_outline,
                title: 'Youtube',
                iconColor: Colors.red,
                decorationColor: Colors.red[50],
                subtitle: '',

                onTap: () => openOrNotify(appConfig?.youtubeUrl),
              ),
            ),
            const SizedBox(width: LuminaFaithDesignSystem.spaceSm),
            Expanded(
              child: _actionCard(
                icon: Icons.camera_alt_outlined,
                title: 'Instagram',
                decorationColor: Colors.pink[50],
                iconGradient: const LinearGradient(
                  colors: <Color>[
                    Color(0xFFf9ce34),
                    Color(0xFFee2a7b),
                    Color(0xFF6228d7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                subtitle: '',
                onTap: () => openOrNotify(appConfig?.instagramUrl),
              ),
            ),
          ],
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),

        _actionCard(
          icon: Icons.calendar_today,
          title: 'Próximos Eventos',
          subtitle:
              'Mantente al tanto de todas nuestras actividades y reuniones.',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EventListScreen()),
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        Row(
          children: [
            Expanded(
              child: _actionCard(
                icon: Icons.favorite_border,
                title: 'Donaciones',
                subtitle: 'Siembra en el Reino.',
                onTap: _addDonation,
              ),
            ),
            const SizedBox(width: LuminaFaithDesignSystem.spaceSm),
            Expanded(
              child: _actionCard(
                icon: Icons.play_circle_outline,
                title: 'Ver en Vivo',
                subtitle: 'Transmisión dominical.',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Proximamente...')),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    double? titleSize,
    Color? decorationColor,
    Color? iconColor,
    Gradient? iconGradient,
  }) {
    final Widget iconWidget = Icon(
      icon,
      color: iconGradient == null
          ? (iconColor ?? LuminaFaithDesignSystem.primary)
          : Colors.white,
      size: 24,
    );
    return SizedBox(
      width: double.infinity,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color:
                        decorationColor ??
                        LuminaFaithDesignSystem.primaryContainer.withValues(
                          alpha: 0.1,
                        ),
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusDefault,
                    ),
                  ),
                  child: iconGradient == null
                      ? iconWidget
                      : ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) =>
                              iconGradient.createShader(bounds),
                          child: iconWidget,
                        ),
                ),
                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: LuminaFaithDesignSystem.bodyLg.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize:
                          titleSize ?? LuminaFaithDesignSystem.bodyLg.fontSize,
                      color: LuminaFaithDesignSystem.onBackground,
                    ),
                  ),
                ),

                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      color: LuminaFaithDesignSystem.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLatestSermon() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusLg,
                  ),
                  child: Image.asset(
                    'assets/images/church_stage.png',
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: const BoxDecoration(
                    color: LuminaFaithDesignSystem.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              'ÚLTIMO MENSAJE',
              style: LuminaFaithDesignSystem.labelMd.copyWith(
                color: LuminaFaithDesignSystem.primaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Caminando por Fe, No por Vista',
              style: LuminaFaithDesignSystem.headlineSm.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'En la prédica de esta semana, el Pastor explora cómo mantener la esperanza en tiempos de incertidumbre basándose en los principios de la Palabra. No te pierdas esta enseñanza transformadora.',
              style: LuminaFaithDesignSystem.bodyMd,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: LuminaFaithDesignSystem.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Publicado hace 2 días',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40.0),
                  side: const BorderSide(
                    color: LuminaFaithDesignSystem.cardBorderColor,
                    width: 1.0,
                  ),
                  backgroundColor: LuminaFaithDesignSystem.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusDefault,
                    ),
                  ),
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Proximamente...')),
                ),
                child: Text(
                  'Explorar más mensajes',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    color: LuminaFaithDesignSystem.onBackground,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionProjectCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Proyecto de Misión',
              style: LuminaFaithDesignSystem.headlineSm.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ayúdanos a llevar esperanza a nuevas comunidades este mes.',
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progreso de la meta',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${(_fundraisingProgress * 100).toInt()}%',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    fontWeight: FontWeight.bold,
                    color: LuminaFaithDesignSystem.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusFull,
              ),
              child: SizedBox(
                height: 10.0,
                child: LinearProgressIndicator(
                  value: _fundraisingProgress,
                  backgroundColor: LuminaFaithDesignSystem.surfaceContainer,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    LuminaFaithDesignSystem.primaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '\$${(20000 * _fundraisingProgress).toInt()} / \$20,000',
                    style: LuminaFaithDesignSystem.bodyMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: LuminaFaithDesignSystem.onBackground,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: _addDonation,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Apoyar ahora',
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                          color: LuminaFaithDesignSystem.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: LuminaFaithDesignSystem.primary,
                      ),
                    ],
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

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../design_system.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
import '../../domain/entities/church_social_links.dart';
import '../../domain/entities/member_profile.dart';
import '../providers/app_config_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/churches_provider.dart';
import '../providers/events_provider.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_appointments_provider.dart';
import '../providers/news_detail_provider.dart';
import '../providers/news_provider.dart';
import '../providers/statistics_provider.dart';
import '../providers/volunteering_config_provider.dart';
import '../widgets/member_growth_chart.dart';
import 'events/event_detail_screen.dart';
import 'events/event_list_screen.dart';
import 'news/news_detail_screen.dart';
import 'news/news_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  const HomeScreen({super.key, required this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _statsRequestedForSession = false;
  bool _showAdminMetrics = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChurchesProvider>().loadChurches();
        context.read<EventsProvider>().loadEvents();
        final member = context.read<MemberSessionProvider>().profile;
        context.read<NewsProvider>().loadFirst(
          documentNumber: member?.documentNumber,
        );
        if (member != null) {
          sl<MyAppointmentsProvider>().loadFirst(member.id);
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    final futures = <Future>[];
    futures.add(context.read<ChurchesProvider>().loadChurches());
    futures.add(context.read<EventsProvider>().loadEvents(forceRefresh: true));
    final member = context.read<MemberSessionProvider>().profile;
    futures.add(
      context.read<NewsProvider>().loadFirst(
        documentNumber: member?.documentNumber,
      ),
    );
    if (member != null) {
      futures.add(sl<MyAppointmentsProvider>().refresh(member.id));
    }
    if (context.read<AuthProvider>().isAuthenticated) {
      futures.add(context.read<StatisticsProvider>().load());
    }
    await Future.wait(futures);
  }

  String _getNextServiceLabel(List<Church> churches) {
    if (churches.isEmpty) return 'Consultando sedes...';

    final now = DateTime.now();
    final currentWeekday = now.weekday; // 1 = Lunes ... 7 = Domingo
    final currentMinutes = now.hour * 60 + now.minute;

    ChurchService? bestService;
    String? bestChurchName;
    int minDiffMinutes = 999999;

    for (final church in churches) {
      for (final service in church.services) {
        final parts = service.startTime.split(':');
        if (parts.length < 2) continue;
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;
        final serviceMinutes = hour * 60 + minute;

        int dayDiff = service.day - currentWeekday;
        if (dayDiff < 0 || (dayDiff == 0 && serviceMinutes <= currentMinutes)) {
          dayDiff += 7;
        }

        final totalDiff = dayDiff * 24 * 60 + (serviceMinutes - currentMinutes);
        if (totalDiff < minDiffMinutes) {
          minDiffMinutes = totalDiff;
          bestService = service;
          bestChurchName = church.name;
        }
      }
    }

    if (bestService != null) {
      final parts = bestService.startTime.split(':');
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      final displayMinute = minute.toString().padLeft(2, '0');
      final shortDay = switch (bestService.day) {
        1 => 'Lun',
        2 => 'Mar',
        3 => 'Mié',
        4 => 'Jue',
        5 => 'Vie',
        6 => 'Sáb',
        7 => 'Dom',
        _ => 'Día ${bestService.day}',
      };
      final shortChurch = bestChurchName != null
          ? ' (${bestChurchName.replaceAll('IUMEC', '').trim()})'
          : '';
      return '$shortDay $displayHour:$displayMinute $period$shortChurch';
    }

    return 'Consulta horarios en sedes';
  }

  String _shortMonth(int month) {
    const months = [
      '',
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    return (month >= 1 && month <= 12) ? months[month] : '';
  }

  String _shortWeekday(int weekday) {
    const days = ['', 'LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return (weekday >= 1 && weekday <= 7) ? days[weekday] : '';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  static String _extractPlainText(String htmlOrText) {
    if (htmlOrText.isEmpty) return '';
    var text = htmlOrText;
    // Decode double-escaped entities
    if (text.contains('&amp;lt;') || text.contains('&amp;gt;')) {
      text = text.replaceAll('&amp;', '&');
    }
    // Decode HTML entities
    text = text
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ');
    // Strip HTML tags
    text = text.replaceAll(RegExp(r'<[^>]*>'), ' ');
    // Clean extra whitespace
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalMargin = LuminaFaithDesignSystem.getPageMargin(
      context,
    );
    final auth = context.watch<AuthProvider>();
    final memberSession = context.watch<MemberSessionProvider>();
    final stats = context.watch<StatisticsProvider>();
    final churchesProvider = context.watch<ChurchesProvider>();
    final eventsProvider = context.watch<EventsProvider>();
    final newsProvider = context.watch<NewsProvider>();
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

    final member = memberSession.profile;
    final nextServiceLabel = _getNextServiceLabel(churchesProvider.churches);

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: LuminaFaithDesignSystem.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Session Top Bar with show/hide metrics button (exact design from screenshot)
            if (auth.isAuthenticated)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalMargin,
                  12,
                  horizontalMargin,
                  0,
                ),
                child: _buildAdminHeaderBar(auth, stats),
              ),

            // Member Identified Banner (Exact match to user screenshot)
            if (member != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalMargin,
                  12,
                  horizontalMargin,
                  0,
                ),
                child: _buildMemberWelcomeCard(
                  member,
                  churchesProvider.churches,
                ),
              ),

            // 1. Hero Welcome Card (Bienvenidos a Casa)
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalMargin,
                14,
                horizontalMargin,
                16,
              ),
              child: _buildHeroCard(nextServiceLabel),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Panel Administrativo (Toggled from the top admin bar)
                  if (auth.isAuthenticated && _showAdminMetrics) ...[
                    _sectionHeader('Panel Administrativo', () => stats.load()),
                    _buildMemberStatsSection(stats),
                    const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
                  ],

                  // 3. Acceso Directo (Acciones Rápidas)
                  _sectionHeader('Acciones Rápidas', null),
                  _buildQuickActionsGrid(volunteeringEnabled),
                  const SizedBox(height: LuminaFaithDesignSystem.spaceLg),

                  // 4. Featured Upcoming Event Card (REAL GraceOS events)
                  _sectionHeader(
                    'Próximos Eventos',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EventListScreen(),
                      ),
                    ),
                  ),
                  _buildFeaturedEventCard(eventsProvider),
                  const SizedBox(height: LuminaFaithDesignSystem.spaceLg),

                  // 5. Featured News / Community Announcement Card (REAL GraceOS news)
                  _sectionHeader(
                    'Noticias & Anuncios',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MultiProvider(
                          providers: [
                            ChangeNotifierProvider.value(
                              value: sl<MemberSessionProvider>(),
                            ),
                            ChangeNotifierProvider.value(
                              value: sl<NewsProvider>(),
                            ),
                          ],
                          child: const NewsListScreen(),
                        ),
                      ),
                    ),
                  ),
                  _buildFeaturedNewsCard(newsProvider),
                  const SizedBox(height: LuminaFaithDesignSystem.spaceLg),

                  // 6. Official Social Media Channels (Real Brand SVG Icons)
                  _buildSocialChannelsCard(
                    appConfig,
                    churchesProvider.churches,
                  ),
                  const SizedBox(height: 16),

                  // Footer info
                  Center(
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ClipOval(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: Image(
                                  image: AssetImage('assets/logo.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Iglesia Unión Misionera Evangélica Colombia',
                              style: LuminaFaithDesignSystem.bodySm.copyWith(
                                color: LuminaFaithDesignSystem.secondary
                                    .withValues(alpha: 0.8),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Palabra • Fe • Acción',
                          style: LuminaFaithDesignSystem.bodySm.copyWith(
                            color: LuminaFaithDesignSystem.secondary.withValues(
                              alpha: 0.5,
                            ),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Admin Session Top Bar (Exact design from user screenshot) ───────────────
  Widget _buildAdminHeaderBar(AuthProvider auth, StatisticsProvider stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sesión Administrativa: ${auth.user?.name ?? 'Pastores & Líderes'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  stats.statistics != null
                      ? '${stats.statistics!.totalMembers} miembros registrados'
                      : 'Pastores & Líderes IUMEC',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF34D399),
              side: const BorderSide(color: Color(0xFF059669)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () =>
                setState(() => _showAdminMetrics = !_showAdminMetrics),
            icon: Icon(
              _showAdminMetrics
                  ? Icons.visibility_off_outlined
                  : Icons.insights_outlined,
              size: 13,
            ),
            label: Text(
              _showAdminMetrics ? 'Ocultar' : 'Métricas',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ── Admin Member Statistics Section (Exact Original Design from Image 2) ──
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
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero Card ─────────────────────────────────────────────────────────────
  Widget _buildHeroCard(String nextServiceLabel) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E5200), Color(0xFF2A6C00), Color(0xFF164100)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF164100).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusFull,
                  ),
                ),
                child: Text(
                  'IUMEC • CASA DE ORACIÓN',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                '+Palabra +Fe +Acción',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Bienvenidos a Casa',
            style: LuminaFaithDesignSystem.headlineLg.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Encuentra tu lugar de crecimiento espiritual, comunión fraternal y servicio en nuestras sedes.',
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: LuminaFaithDesignSystem.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: LuminaFaithDesignSystem.bodySm.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                            ),
                            children: [
                              const TextSpan(text: 'Próximo Culto: '),
                              TextSpan(
                                text: nextServiceLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                    foregroundColor: const Color(0xFF082100),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 1,
                  ),
                  onPressed: () => widget.onNavigateToTab(1),
                  child: const Text(
                    'Ver Horarios',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Member Welcome Card (Exact match to user screenshot) ───────────────────
  Widget _buildMemberWelcomeCard(MemberProfile member, List<Church> churches) {
    String churchName = 'Sede Central';
    if (member.churchId != null) {
      final match = churches
          .where((c) => c.id == member.churchId.toString())
          .firstOrNull;
      if (match != null) {
        churchName = match.name;
      }
    }

    final initials = _memberInitials(member);
    final appts = sl<MyAppointmentsProvider>();
    final apptCount = appts.items.length;
    final apptLabel = apptCount > 0
        ? 'Mis Citas ($apptCount) →'
        : 'Mis Citas →';

    return Container(
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF1E5200),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'C.C. ${member.documentNumber} • $churchName',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => widget.onNavigateToTab(3),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          apptLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Color(0xFF2A6C00),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _memberInitials(MemberProfile member) {
    final f = member.firstName.trim();
    final l = member.lastName.trim();
    if (f.isNotEmpty && l.isNotEmpty) {
      return '${f[0]}${l[0]}'.toUpperCase();
    }
    if (member.fullName.trim().isNotEmpty) {
      final parts = member.fullName.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return parts[0][0].toUpperCase();
    }
    return 'M';
  }

  // ── Quick Access 4-Columns Grid (Acciones Rápidas) ─────────────────────────
  Widget _buildQuickActionsGrid(bool volunteeringEnabled) {
    return Row(
      children: [
        Expanded(
          child: _quickActionButton(
            label: 'Sedes',
            icon: Icons.home_work_outlined,
            iconColor: const Color(0xFF2A6C00),
            bgColor: const Color(0xFFE8F5E9),
            onTap: () => widget.onNavigateToTab(1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _quickActionButton(
            label: 'Eventos',
            icon: Icons.calendar_month_outlined,
            iconColor: const Color(0xFFB45309),
            bgColor: const Color(0xFFFEF3C7),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EventListScreen()),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _quickActionButton(
            label: 'Citas',
            icon: Icons.access_time_outlined,
            iconColor: const Color(0xFF1D4ED8),
            bgColor: const Color(0xFFEFF6FF),
            onTap: () => widget.onNavigateToTab(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ExcludeSemantics(
            child: _quickActionButton(
              label: volunteeringEnabled ? 'Servir' : 'Registro',
              icon: volunteeringEnabled
                  ? LucideIcons.heartHandshake
                  : Icons.person_add_alt_outlined,
              iconColor: const Color(0xFFBE123C),
              bgColor: const Color(0xFFFFF1F2),
              onTap: () => widget.onNavigateToTab(volunteeringEnabled ? 5 : 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickActionButton({
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(icon, color: iconColor, size: 20)),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: LuminaFaithDesignSystem.onBackground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── Featured Next Event Card (REAL DATA) ───────────────────────────────────
  Widget _buildFeaturedEventCard(EventsProvider eventsProvider) {
    if (eventsProvider.status == EventsStatus.loading &&
        eventsProvider.events.isEmpty) {
      return Container(
        height: 72,
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (eventsProvider.events.isNotEmpty) {
      final event = eventsProvider.events.first;
      final start = event.startDate;
      final dayStr = start.day.toString();
      final monthStr = _shortMonth(start.month);
      final weekdayStr = _shortWeekday(start.weekday);
      final timeStr = _formatTime(start);

      return InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: eventsProvider,
              child: EventDetailScreen(event: event),
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LuminaFaithDesignSystem.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Calendar Badge
              Container(
                width: 54,
                height: 62,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA5D6A7)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      monthStr,
                      style: LuminaFaithDesignSystem.labelMd.copyWith(
                        color: LuminaFaithDesignSystem.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      dayStr,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF191C1D),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      weekdayStr,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.secondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // Event Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: LuminaFaithDesignSystem.primaryContainer
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            !event.isPaid ? 'Entrada Libre' : 'Inscripción',
                            style: LuminaFaithDesignSystem.labelMd.copyWith(
                              color: LuminaFaithDesignSystem.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          timeStr,
                          style: LuminaFaithDesignSystem.bodySm.copyWith(
                            color: LuminaFaithDesignSystem.secondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      style: LuminaFaithDesignSystem.bodyLg.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: LuminaFaithDesignSystem.onBackground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.church?['name'] as String? ??
                          event.location ??
                          'Sede IUMEC',
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.secondary,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: LuminaFaithDesignSystem.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Authentic Empty State when no events are scheduled in backend
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: Color(0xFFB45309),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próximas Actividades Especiales',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sin eventos públicos por ahora. Conoce los cultos semanales.',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => widget.onNavigateToTab(1),
            child: const Text(
              'Ver Sedes',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Featured News Card (REAL DATA + CLEAN PLAIN TEXT SNIPPET) ─────────────
  Widget _buildFeaturedNewsCard(NewsProvider newsProvider) {
    if (newsProvider.items.isNotEmpty) {
      final news = newsProvider.items.first;
      final plainSnippet = _extractPlainText(news.content);

      return InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider(
              create: (_) => sl<NewsDetailProvider>(),
              child: NewsDetailScreen(newsId: news.id, initialNews: news),
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: LuminaFaithDesignSystem.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 100,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        news.category ?? 'Comunicado',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      news.publishedAt != null
                          ? '${news.publishedAt!.day} ${_shortMonth(news.publishedAt!.month)} ${news.publishedAt!.year}'
                          : 'Publicado recientemente',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      news.title,
                      style: LuminaFaithDesignSystem.bodyLg.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: LuminaFaithDesignSystem.onBackground,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (plainSnippet.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        plainSnippet,
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                          color: LuminaFaithDesignSystem.secondary,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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

    // Authentic Empty State when no news is available
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: Color(0xFF1D4ED8),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Boletín & Comunicados IUMEC',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Entérate de anuncios oficiales, testimonios y proyectos.',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MultiProvider(
                  providers: [
                    ChangeNotifierProvider.value(
                      value: sl<MemberSessionProvider>(),
                    ),
                    ChangeNotifierProvider.value(value: sl<NewsProvider>()),
                  ],
                  child: const NewsListScreen(),
                ),
              ),
            ),
            child: const Text(
              'Explorar',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Official Social Media Channels (Single Unified Card) ──────────────────
  Widget _buildSocialChannelsCard(AppConfig? appConfig, List<Church> churches) {
    ChurchSocialLinks? churchSocials;
    for (final c in churches) {
      if (c.socialLinks.hasAny) {
        churchSocials = c.socialLinks;
        break;
      }
    }

    final fbUrl =
        churchSocials?.facebookUrl ??
        appConfig?.facebookUrl ??
        'https://www.facebook.com/iumec.oficial';
    final ytUrl =
        churchSocials?.youtubeUrl ??
        appConfig?.youtubeUrl ??
        'https://www.youtube.com/@iumecoficial';
    final igUrl =
        churchSocials?.instagramUrl ??
        appConfig?.instagramUrl ??
        'https://www.instagram.com/iumec.oficial/';
    final ttUrl =
        churchSocials?.tiktokUrl ??
        appConfig?.tiktokUrl ??
        'https://www.tiktok.com/@iumecoficial';
    final webUrl =
        churchSocials?.websiteUrl ??
        appConfig?.websiteUrl ??
        'https://www.iumec.org/';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Canales Oficiales IUMEC',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: LuminaFaithDesignSystem.onBackground,
                ),
              ),
              Text(
                'Síguenos',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _socialIconButton(
                icon: FontAwesomeIcons.facebookF,
                iconColor: const Color(0xFF1877F2),
                bgColor: const Color(0xFF1877F2).withValues(alpha: 0.1),
                url: fbUrl,
                tooltip: 'Facebook',
              ),
              _socialIconButton(
                icon: FontAwesomeIcons.youtube,
                iconColor: const Color(0xFFFF0000),
                bgColor: const Color(0xFFFF0000).withValues(alpha: 0.1),
                url: ytUrl,
                tooltip: 'YouTube',
              ),
              _socialIconButton(
                icon: FontAwesomeIcons.instagram,
                iconColor: const Color(0xFFE4405F),
                bgColor: const Color(0xFFE4405F).withValues(alpha: 0.1),
                url: igUrl,
                tooltip: 'Instagram',
              ),
              _socialIconButton(
                icon: FontAwesomeIcons.tiktok,
                iconColor: Colors.black87,
                bgColor: Colors.black.withValues(alpha: 0.08),
                url: ttUrl,
                tooltip: 'TikTok',
              ),
              _socialIconButton(
                icon: FontAwesomeIcons.globe,
                iconColor: const Color(0xFF2A6C00),
                bgColor: const Color(0xFF2A6C00).withValues(alpha: 0.1),
                url: webUrl,
                tooltip: 'Sitio Web',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _socialIconButton({
    required FaIconData icon,
    required Color iconColor,
    required Color bgColor,
    required String? url,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          if (url != null && url.isNotEmpty) {
            openExternalUrl(url);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: FaIcon(icon, color: iconColor, size: 20)),
        ),
      ),
    );
  }

  // ── Section Header Helper ─────────────────────────────────────────────────
  Widget _sectionHeader(String title, VoidCallback? onAction) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: LuminaFaithDesignSystem.headlineSm.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                'Ver todos',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

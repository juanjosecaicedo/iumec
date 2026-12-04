import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/system_statistics_model.dart';
import 'package:iumec/data/sources/remote/statistics_remote_data_source.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_page.dart';
import 'package:iumec/domain/entities/member_statistics.dart';
import 'package:iumec/domain/entities/system_statistics.dart';
import 'package:iumec/domain/repositories/statistics_repository.dart';
import 'package:iumec/domain/usecases/get_area_charts_usecase.dart';
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart';
import 'package:iumec/domain/usecases/get_system_statistics_usecase.dart';
import 'package:iumec/presentation/providers/statistics_provider.dart';
import 'package:iumec/presentation/widgets/church_selector_field.dart';
import 'package:iumec/presentation/widgets/statistics/admin_statistics_dashboard.dart';

Map<String, dynamic> _buildAreaChartJson({
  required String key,
  required String title,
  required String description,
  required String subtype,
  required Map<String, Map<String, String>> config,
  required List<Map<String, dynamic>> points,
  required double total,
  required double growth,
  required Map<String, num> seriesTotals,
  List<int> churchIds = const [1, 2],
}) {
  return {
    'key': key,
    'title': title,
    'description': description,
    'chart_type': 'area',
    'subtype': subtype,
    'x_axis_key': 'date',
    'chart_data': points,
    'chart_config': config,
    'summary': {
      'total': total,
      'average': points.isEmpty ? 0 : total / points.length,
      'growth_percentage': growth,
      'peak': {'date': points.last['date'], 'value': 120},
      'series_totals': seriesTotals,
    },
    'filters': {
      'start_date': '2026-05-01',
      'end_date': '2026-10-31',
      'group_by': 'month',
      'church_ids': churchIds,
    },
  };
}

Map<String, dynamic> _buildFullStatisticsPayload({
  List<int> churchIds = const [1, 2],
}) {
  return {
    'data': {
      'members': {
        'total_members': 342,
        'total_members_current_month': 18,
        'total_members_previous_month': 12,
        'growth_percentage': 50,
        'member_growth_chart_data': {
          'chart_data': [
            {'month': 'Junio', 'members': 290, 'new_members': 8},
            {'month': 'Julio', 'members': 302, 'new_members': 12},
            {'month': 'Agosto', 'members': 312, 'new_members': 10},
            {'month': 'Septiembre', 'members': 320, 'new_members': 8},
            {'month': 'Octubre', 'members': 330, 'new_members': 10},
            {'month': 'Noviembre', 'members': 342, 'new_members': 18},
          ],
          'summary': {
            'current_total': 342,
            'starting_total': 282,
            'total_growth': 60,
            'growth_percentage': 21.28,
            'average_monthly_growth': 11.0,
            'period': 'Jun 2026 - Nov 2026',
          },
        },
      },
      'events': {
        'events_of_month': 6,
        'total_events_current_month': 6,
        'total_events_previous_month': 4,
        'growth_percentage': 50,
        'completed_events': 24,
        'upcoming_events_this_week': 2,
        'total_attendance': 1280,
        'average_attendance_per_event': 85,
        'attendance_rate': 78,
        'events_by_month_chart': {
          'chart_data': [
            {'month': 'Enero', 'events': 3},
            {'month': 'Febrero', 'events': 4},
            {'month': 'Marzo', 'events': 2},
            {'month': 'Abril', 'events': 5},
            {'month': 'Mayo', 'events': 4},
            {'month': 'Junio', 'events': 6},
            {'month': 'Julio', 'events': 3},
            {'month': 'Agosto', 'events': 4},
            {'month': 'Septiembre', 'events': 5},
            {'month': 'Octubre', 'events': 4},
            {'month': 'Noviembre', 'events': 6},
            {'month': 'Diciembre', 'events': 2},
          ],
          'summary': {
            'total_events': 48,
            'average_per_month': 4.0,
            'most_active_month': 'Junio',
            'least_active_month': 'Marzo',
            'year': 2026,
          },
        },
      },
      'incomes': {
        'total_incomes_current_month': 4850000,
        'total_incomes_previous_month': 4200000,
        'growth_percentage': 15.48,
        'total_week': 1250000,
        'total_month': '\$4.850.000',
        'total_year': '\$52.400.000',
        'vs_previous_month': 650000,
      },
      'event_attendance': {
        'overall_average_attendance': 82,
        'current_month_average_attendance': 94,
        'previous_month_average_attendance': 80,
        'growth_percentage': 17.5,
        'events_by_month': 6,
        'events_by_date_range': 6,
        'active_members': 268,
        'weekly_attendance_stats': [
          {'service': 'Culto Dominical', 'attendees': 210},
          {'service': 'Culto Miércoles', 'attendees': 95},
          {'service': 'Jóvenes', 'attendees': 74},
          {'service': 'Oración', 'attendees': 52},
        ],
      },
      'financial': {
        'year': 2026,
        'income_vs_expenses': {
          'tooltip_data': [
            {
              'month': 'Enero',
              'incomes': 4100000,
              'expenses': 2900000,
              'difference': '\$1.200.000',
              'is_profit': true,
            },
            {
              'month': 'Febrero',
              'incomes': 3800000,
              'expenses': 3950000,
              'difference': '\$150.000',
              'is_profit': false,
            },
            {
              'month': 'Marzo',
              'incomes': 4500000,
              'expenses': 3100000,
              'difference': '\$1.400.000',
              'is_profit': true,
            },
          ],
        },
        'donation_types': {
          'tooltip_data': [
            {
              'category': 'Misiones',
              'amount': 1500000,
              'percentage': 45,
              'donation_count': 24,
              'campaign_count': 2,
              'fill': '#164100',
            },
            {
              'category': 'Construcción',
              'amount': 1000000,
              'percentage': 30,
              'donation_count': 14,
              'campaign_count': 1,
              'fill': '#F59E0B',
            },
            {
              'category': 'Ayuda Social',
              'amount': 833333,
              'percentage': 25,
              'donation_count': 18,
              'campaign_count': 2,
              'fill': '#0EA5E9',
            },
          ],
          'legend': [
            {
              'name': 'Misiones',
              'color': '#164100',
              'percentage': '45%',
              'amount': '\$1.500.000',
            },
            {
              'name': 'Construcción',
              'color': '#F59E0B',
              'percentage': '30%',
              'amount': '\$1.000.000',
            },
            {
              'name': 'Ayuda Social',
              'color': '#0EA5E9',
              'percentage': '25%',
              'amount': '\$833.333',
            },
          ],
          'summary': {
            'total': '\$3.333.333',
            'categories_count': 3,
            'total_donations': 56,
            'total_campaigns': 5,
          },
        },
      },
      'area_charts': {
        'attendance_trend': _buildAreaChartJson(
          key: 'attendance_trend',
          title: 'Tendencia de Asistencia',
          description: 'Miembros regulares vs Nuevos visitantes',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'members': {'label': 'Miembros Regulares', 'color': 'var(--chart-1)'},
            'visitors': {'label': 'Nuevos Visitantes', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'members': 180, 'visitors': 22, 'total': 202},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'members': 195, 'visitors': 28, 'total': 223},
            {'date': '2026-10', 'period': 'Octubre 2026', 'members': 210, 'visitors': 34, 'total': 244},
          ],
          total: 669,
          growth: 16.7,
          seriesTotals: {'members': 585, 'visitors': 84},
        ),
        'financial_flow': _buildAreaChartJson(
          key: 'financial_flow',
          title: 'Flujo de Caja Financiero',
          description: 'Ingresos, egresos y balance neto',
          subtype: 'interactive',
          churchIds: churchIds,
          config: {
            'incomes': {'label': 'Ingresos', 'color': 'var(--chart-1)'},
            'expenses': {'label': 'Egresos', 'color': 'var(--chart-2)'},
            'net': {'label': 'Flujo Neto', 'color': 'var(--chart-3)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'incomes': 4100000, 'expenses': 2800000, 'net': 1300000},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'incomes': 4500000, 'expenses': 3000000, 'net': 1500000},
            {'date': '2026-10', 'period': 'Octubre 2026', 'incomes': 4850000, 'expenses': 3100000, 'net': 1750000},
          ],
          total: 22350000,
          growth: 18.3,
          seriesTotals: {'incomes': 13450000, 'expenses': 8900000},
        ),
        'member_growth': _buildAreaChartJson(
          key: 'member_growth',
          title: 'Crecimiento de Membresía y Compromiso',
          description: 'Nuevos miembros, bautismos y decisiones',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'new_members': {'label': 'Nuevos Miembros', 'color': 'var(--chart-1)'},
            'baptisms': {'label': 'Bautismos', 'color': 'var(--chart-2)'},
            'decisions': {'label': 'Decisiones de Fe', 'color': 'var(--chart-3)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'new_members': 10, 'baptisms': 5, 'decisions': 7},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'new_members': 12, 'baptisms': 8, 'decisions': 9},
            {'date': '2026-10', 'period': 'Octubre 2026', 'new_members': 18, 'baptisms': 11, 'decisions': 14},
          ],
          total: 94,
          growth: 80.0,
          seriesTotals: {'new_members': 40, 'baptisms': 24, 'decisions': 30},
        ),
        'visitor_conversion': _buildAreaChartJson(
          key: 'visitor_conversion',
          title: 'Embudo de Consolidación de Visitantes',
          description: 'Visitantes, seguimientos y convertidos',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'visitors': {'label': 'Visitantes', 'color': 'var(--chart-1)'},
            'followups': {'label': 'Seguimientos', 'color': 'var(--chart-2)'},
            'conversions': {'label': 'Convertidos', 'color': 'var(--chart-3)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'visitors': 22, 'followups': 18, 'conversions': 6},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'visitors': 28, 'followups': 24, 'conversions': 9},
          ],
          total: 107,
          growth: 27.3,
          seriesTotals: {'visitors': 50, 'followups': 42, 'conversions': 15},
        ),
        'pastoral_care': _buildAreaChartJson(
          key: 'pastoral_care',
          title: 'Cuidado Pastoral y Consejería',
          description: 'Citas realizadas, agendadas y ausencias',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'completed': {'label': 'Realizadas', 'color': 'var(--chart-1)'},
            'scheduled': {'label': 'Agendadas', 'color': 'var(--chart-2)'},
            'absent': {'label': 'Ausencias', 'color': 'var(--chart-3)'},
            'cancelled': {'label': 'Canceladas', 'color': 'var(--chart-4)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'completed': 14, 'scheduled': 6, 'absent': 2, 'cancelled': 1},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'completed': 19, 'scheduled': 8, 'absent': 1, 'cancelled': 2},
          ],
          total: 53,
          growth: 35.7,
          seriesTotals: {'completed': 33, 'scheduled': 14, 'absent': 3, 'cancelled': 3},
        ),
        'discipleship_pipeline': _buildAreaChartJson(
          key: 'discipleship_pipeline',
          title: 'Trayectoria de Discipulado',
          description: 'Inscripciones vs graduados',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'enrolled': {'label': 'Inscripciones', 'color': 'var(--chart-1)'},
            'completed': {'label': 'Graduados', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'enrolled': 30, 'completed': 12},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'enrolled': 42, 'completed': 22},
          ],
          total: 106,
          growth: 40.0,
          seriesTotals: {'enrolled': 72, 'completed': 34},
        ),
        'event_performance': _buildAreaChartJson(
          key: 'event_performance',
          title: 'Inscripciones y Asistencia a Eventos',
          description: 'Registros vs asistentes confirmados',
          subtype: 'step',
          churchIds: churchIds,
          config: {
            'registrations': {'label': 'Inscripciones', 'color': 'var(--chart-1)'},
            'checked_in': {'label': 'Asistentes Confirmados', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'registrations': 110, 'checked_in': 88},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'registrations': 140, 'checked_in': 118},
          ],
          total: 456,
          growth: 27.3,
          seriesTotals: {'registrations': 250, 'checked_in': 206},
        ),
        'donation_trends': _buildAreaChartJson(
          key: 'donation_trends',
          title: 'Tendencia de Donaciones',
          description: 'Recaudación en campañas especiales',
          subtype: 'gradient',
          churchIds: churchIds,
          config: {
            'amount': {'label': 'Monto Recaudado', 'color': 'var(--chart-1)'},
            'count': {'label': 'Cantidad de Donaciones', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'amount': 1200000, 'count': 18},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'amount': 2133333, 'count': 38},
          ],
          total: 3333333,
          growth: 77.8,
          seriesTotals: {'amount': 3333333},
        ),
        'volunteer_coverage': _buildAreaChartJson(
          key: 'volunteer_coverage',
          title: 'Participación Ministerial y Voluntariado',
          description: 'Postulaciones vs voluntarios aprobados',
          subtype: 'stacked',
          churchIds: churchIds,
          config: {
            'enrolled': {'label': 'Postulaciones', 'color': 'var(--chart-1)'},
            'approved': {'label': 'Voluntarios Aprobados', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'enrolled': 25, 'approved': 20},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'enrolled': 32, 'approved': 27},
          ],
          total: 104,
          growth: 28.0,
          seriesTotals: {'enrolled': 57, 'approved': 47},
        ),
        'inventory_valuation': _buildAreaChartJson(
          key: 'inventory_valuation',
          title: 'Valorización Acumulada del Inventario',
          description: 'Activos físicos adquiridos',
          subtype: 'step',
          churchIds: churchIds,
          config: {
            'total_value': {'label': 'Valor de Activos', 'color': 'var(--chart-1)'},
            'items_count': {'label': 'Artículos Adquiridos', 'color': 'var(--chart-2)'},
          },
          points: [
            {'date': '2026-08', 'period': 'Agosto 2026', 'total_value': 8500000, 'items_count': 12},
            {'date': '2026-09', 'period': 'Septiembre 2026', 'total_value': 12300000, 'items_count': 19},
          ],
          total: 20800000,
          growth: 44.7,
          seriesTotals: {'total_value': 20800000},
        ),
      },
    },
  };
}

class _FakeStatisticsRepository implements StatisticsRepository {
  int systemCalls = 0;
  int areaChartCalls = 0;
  int? lastChurchId;
  String? lastGroupBy;
  bool failAreaCharts = false;

  @override
  Future<MemberStatistics> getMemberStatistics() async {
    final sys = await getSystemStatistics();
    return sys.members;
  }

  @override
  Future<SystemStatistics> getSystemStatistics({
    int? churchId,
    int? year,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async {
    systemCalls++;
    lastChurchId = churchId;
    lastGroupBy = groupBy;
    final payload = _buildFullStatisticsPayload(
      churchIds: churchId != null ? [churchId] : [1, 2],
    );
    return SystemStatisticsModel.fromJson(
      payload['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<Map<String, AreaChartStatistics>> getAreaCharts({
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async {
    areaChartCalls++;
    lastChurchId = churchId;
    lastGroupBy = groupBy;
    if (failAreaCharts) {
      throw const ServerFailure('Error al cargar gráficas');
    }
    final payload = _buildFullStatisticsPayload(
      churchIds: churchId != null ? [churchId] : [1, 2],
    );
    final rawCharts =
        (payload['data'] as Map<String, dynamic>)['area_charts']
            as Map<String, dynamic>;
    return AreaChartStatisticsModel.mapFromJson(rawCharts);
  }
}

class _FakeGetChurchesPagedUseCase implements GetChurchesPagedUseCase {
  @override
  Future<ChurchPage> call(GetChurchesPagedParams params) async {
    const all = [
      Church(id: '1', name: 'Sede Central', city: 'Bogotá'),
      Church(id: '2', name: 'Sede Norte', city: 'Medellín'),
      Church(id: '3', name: 'Sede No Autorizada', city: 'Cali'),
    ];
    final q = params.search?.toLowerCase() ?? '';
    final filtered = q.isEmpty
        ? all
        : all.where((c) => c.name.toLowerCase().contains(q)).toList();
    return ChurchPage(
      items: filtered,
      currentPage: 1,
      lastPage: 1,
      total: filtered.length,
    );
  }
}

void main() {
  late GetChurchesPagedUseCase originalGetChurchesPaged;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    setupDependencies();
    originalGetChurchesPaged = sl<GetChurchesPagedUseCase>();
    sl.allowReassignment = true;
    sl.registerLazySingleton<GetChurchesPagedUseCase>(
      () => _FakeGetChurchesPagedUseCase(),
    );
  });

  tearDownAll(() {
    sl.registerLazySingleton<GetChurchesPagedUseCase>(
      () => originalGetChurchesPaged,
    );
    sl.allowReassignment = false;
  });

  group('SystemStatisticsModel JSON Parsing', () {
    test('Parses complete GraceOS /api/v1/statistics payload accurately', () {
      final raw = _buildFullStatisticsPayload()['data'] as Map<String, dynamic>;
      final model = SystemStatisticsModel.fromJson(raw);

      expect(model.members.totalMembers, 342);
      expect(model.members.summary?.totalGrowth, 60);
      expect(model.members.summary?.period, 'Jun 2026 - Nov 2026');

      expect(model.events.eventsOfMonth, 6);
      expect(model.events.attendanceRate, 78);
      expect(model.events.summary?.mostActiveMonth, 'Junio');

      expect(model.incomes.totalMonth, '\$4.850.000');
      expect(model.incomes.totalYear, '\$52.400.000');
      expect(model.incomes.vsPreviousMonth, 650000);

      expect(model.eventAttendance.activeMembers, 268);
      expect(model.eventAttendance.weeklyAttendanceStats.length, 4);
      expect(
        model.eventAttendance.weeklyAttendanceStats.first.service,
        'Culto Dominical',
      );

      expect(model.financial.year, 2026);
      expect(model.financial.incomeVsExpenses.length, 3);
      expect(model.financial.incomeVsExpenses[1].isProfit, isFalse);
      expect(model.financial.donationTypes.tooltipData.length, 3);
      expect(model.financial.donationTypes.summary.total, '\$3.333.333');

      expect(model.areaCharts.length, 10);
      expect(model.chart('attendance_trend')?.summary.total, 669);
      expect(model.scopedChurchIds, [1, 2]);
    });
  });

  group('StatisticsRemoteDataSource HTTP Tests', () {
    test('Sends church_id and parses SystemStatisticsModel', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/statistics');
        expect(request.url.queryParameters['church_id'], '2');
        expect(request.headers['Authorization'], 'Bearer test-token');
        return http.Response(
          jsonEncode(_buildFullStatisticsPayload(churchIds: [2])),
          200,
        );
      });

      final source = StatisticsRemoteDataSource(client);
      final result = await source.getSystemStatistics('test-token', churchId: 2);
      expect(result.members.totalMembers, 342);
      expect(result.scopedChurchIds, [2]);
    });

    test('getAreaCharts passes start_date, end_date and group_by', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/statistics/area-charts');
        expect(request.url.queryParameters['start_date'], '2026-05-01');
        expect(request.url.queryParameters['end_date'], '2026-10-31');
        expect(request.url.queryParameters['group_by'], 'month');
        return http.Response(
          jsonEncode({
            'data': (_buildFullStatisticsPayload()['data']
                as Map<String, dynamic>)['area_charts'],
          }),
          200,
        );
      });

      final source = StatisticsRemoteDataSource(client);
      final charts = await source.getAreaCharts(
        'test-token',
        startDate: '2026-05-01',
        endDate: '2026-10-31',
        groupBy: 'month',
      );
      expect(charts.length, 10);
      expect(charts['financial_flow']?.summary.totalOf('incomes'), 13450000);
    });

    test('Throws ServerFailure on non-200 status', () async {
      final client = MockClient((_) async => http.Response('Unauthorized', 401));
      final source = StatisticsRemoteDataSource(client);
      expect(
        () => source.getSystemStatistics('bad-token'),
        throwsA(isA<ServerFailure>()),
      );
    });
  });

  group('StatisticsProvider Unit Tests', () {
    late _FakeStatisticsRepository repo;
    late StatisticsProvider provider;

    setUp(() {
      repo = _FakeStatisticsRepository();
      provider = StatisticsProvider(
        GetSystemStatisticsUseCase(repo),
        GetAreaChartsUseCase(repo),
      );
    });

    test('load() populates systemStatistics and preserves authorizedChurchIds', () async {
      await provider.load();

      expect(provider.status, StatisticsStatus.loaded);
      expect(provider.systemStatistics, isNotNull);
      expect(provider.statistics?.totalMembers, 342);
      expect(provider.authorizedChurchIds, [1, 2]);

      await provider.setChurchFilter(2);
      expect(provider.selectedChurchId, 2);
      expect(provider.authorizedChurchIds, [1, 2]);
      expect(repo.lastChurchId, 2);
    });

    test('setPeriod() updates area charts without clearing KPIs even on failure', () async {
      await provider.load();
      expect(repo.systemCalls, 1);

      await provider.setPeriod(StatisticsPeriod.oneMonth);
      expect(provider.selectedPeriod, StatisticsPeriod.oneMonth);
      expect(repo.areaChartCalls, 1);
      expect(repo.lastGroupBy, 'day');

      repo.failAreaCharts = true;
      await provider.setPeriod(StatisticsPeriod.oneYear);
      expect(provider.selectedPeriod, StatisticsPeriod.oneYear);
      expect(provider.systemStatistics, isNotNull);
      expect(provider.isLoadingCharts, isFalse);
    });
  });

  group('AdminStatisticsDashboard Widget Tests', () {
    testWidgets('Renders all 5 tabs and period controls cleanly at mobile width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = _FakeStatisticsRepository();
      final provider = StatisticsProvider(
        GetSystemStatisticsUseCase(repo),
        GetAreaChartsUseCase(repo),
      );
      await provider.load();

      final churches = [
        const Church(id: '1', name: 'Sede Central', city: 'Bogotá'),
        const Church(id: '2', name: 'Sede Norte', city: 'Medellín'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          supportedLocales: const [Locale('es'), Locale('en')],
          localizationsDelegates: appLocalizationDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ListenableBuilder(
                listenable: provider,
                builder: (_, _) => AdminStatisticsDashboard(
                  stats: provider,
                  churches: churches,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Resumen tab assertions
      expect(find.text('Miembros Totales'), findsOneWidget);
      expect(find.text('342'), findsOneWidget);
      expect(find.text('Miembros Activos'), findsOneWidget);
      expect(find.text('268'), findsOneWidget);
      expect(find.text('Ingresos del Mes'), findsOneWidget);
      expect(find.text('\$4.850.000'), findsOneWidget);
      expect(find.text('Tendencia de Asistencia'), findsOneWidget);
      expect(find.text('Cuidado Pastoral (Citas)'), findsOneWidget);
      expect(find.text('Donaciones por Categoría'), findsOneWidget);
      expect(find.text('Compromisos Espirituales'), findsOneWidget);
      expect(find.byType(ChurchSelectorField), findsOneWidget);
      expect(find.text('Todas las sedes (2)'), findsOneWidget);

      // Open ChurchSelectorField modal sheet and pick Sede Norte (id: 2)
      await tester.ensureVisible(find.byType(ChurchSelectorField));
      await tester.tap(find.byType(ChurchSelectorField));
      await tester.pumpAndSettle();
      expect(find.text('Seleccionar Iglesia'), findsOneWidget);
      expect(find.text('Sede Central'), findsOneWidget);
      expect(find.text('Sede Norte'), findsOneWidget);
      expect(find.text('Sede No Autorizada'), findsNothing);

      await tester.tap(find.text('Sede Norte'));
      await tester.pumpAndSettle();
      expect(provider.selectedChurchId, 2);
      expect(find.text('Sede Norte'), findsOneWidget);

      // Clear selection back to Todas las sedes
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(provider.selectedChurchId, isNull);
      expect(find.text('Todas las sedes (2)'), findsOneWidget);

      // Switch to Membresía tab
      await tester.ensureVisible(find.text('Membresía'));
      await tester.tap(find.text('Membresía'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevos Miembros (6 Meses)'), findsOneWidget);
      expect(find.text('Resumen de Consolidación de Visitantes'), findsOneWidget);
      expect(find.text('Embudo de Consolidación de Visitantes'), findsOneWidget);

      // Switch to Asistencia tab
      await tester.ensureVisible(find.text('Asistencia'));
      await tester.tap(find.text('Asistencia'));
      await tester.pumpAndSettle();
      expect(find.text('Asistencia por Culto / Servicio'), findsOneWidget);
      expect(find.text('Eventos por Mes (2026)'), findsOneWidget);

      // Switch to Finanzas tab
      await tester.ensureVisible(find.text('Finanzas'));
      await tester.tap(find.text('Finanzas'));
      await tester.pumpAndSettle();
      expect(find.text('Flujo de Caja Financiero'), findsOneWidget);
      expect(find.text('Ingresos vs Egresos 2026'), findsOneWidget);
      expect(find.text('Valorización Acumulada del Inventario'), findsOneWidget);

      // Switch to Ministerios tab
      await tester.ensureVisible(find.text('Ministerios'));
      await tester.tap(find.text('Ministerios'));
      await tester.pumpAndSettle();
      expect(find.text('Actividad por Ministerio'), findsOneWidget);
      expect(find.text('Resumen de Discipulado y Formación'), findsOneWidget);
      expect(find.text('Resumen de Voluntariado Ministerial'), findsOneWidget);

      // Switch period to 1M
      await tester.ensureVisible(find.text('1M'));
      await tester.tap(find.text('1M'));
      await tester.pumpAndSettle();
      expect(provider.selectedPeriod, StatisticsPeriod.oneMonth);
    });

    testWidgets('Handles empty/zero data gracefully without errors', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final emptyModel = SystemStatisticsModel.fromJson(const {});
      final emptyRepo = _StaticStatisticsRepository(emptyModel);
      final provider = StatisticsProvider(
        GetSystemStatisticsUseCase(emptyRepo),
        GetAreaChartsUseCase(emptyRepo),
      );
      await provider.load();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          supportedLocales: const [Locale('es'), Locale('en')],
          localizationsDelegates: appLocalizationDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: AdminStatisticsDashboard(
                stats: provider,
                churches: const [],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Miembros Totales'), findsOneWidget);
      expect(
        find.text(
          'Sin donaciones registradas en campañas durante el mes actual.',
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Asistencia'));
      await tester.tap(find.text('Asistencia'));
      await tester.pumpAndSettle();
      expect(
        find.text('Sin asistencias a cultos registradas en este período.'),
        findsOneWidget,
      );
    });
  });
}

class _StaticStatisticsRepository implements StatisticsRepository {
  final SystemStatistics data;
  _StaticStatisticsRepository(this.data);

  @override
  Future<MemberStatistics> getMemberStatistics() async => data.members;

  @override
  Future<SystemStatistics> getSystemStatistics({
    int? churchId,
    int? year,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async =>
      data;

  @override
  Future<Map<String, AreaChartStatistics>> getAreaCharts({
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async =>
      data.areaCharts;
}

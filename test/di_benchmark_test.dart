import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/utils/token_storage.dart';
import 'package:iumec/data/sources/local/app_config_local_data_source.dart';
import 'package:iumec/data/sources/remote/app_config_remote_data_source.dart';
import 'package:iumec/data/sources/remote/appointment_remote_data_source.dart';
import 'package:iumec/data/sources/remote/attendance_remote_data_source.dart';
import 'package:iumec/data/sources/remote/auth_remote_data_source.dart';
import 'package:iumec/data/sources/remote/church_remote_data_source.dart';
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart';
import 'package:iumec/data/sources/remote/member_remote_data_source.dart';
import 'package:iumec/data/sources/remote/statistics_remote_data_source.dart';
import 'package:iumec/data/sources/remote/volunteer_remote_data_source.dart';
import 'package:iumec/data/sources/remote/volunteering_config_remote_data_source.dart';
import 'package:iumec/domain/repositories/app_config_repository.dart';
import 'package:iumec/domain/repositories/appointment_repository.dart';
import 'package:iumec/domain/repositories/attendance_repository.dart';
import 'package:iumec/domain/repositories/auth_repository.dart';
import 'package:iumec/domain/repositories/church_repository.dart';
import 'package:iumec/domain/repositories/daily_verse_repository.dart';
import 'package:iumec/domain/repositories/daily_verse_video_cache.dart';
import 'package:iumec/domain/repositories/member_repository.dart';
import 'package:iumec/domain/repositories/statistics_repository.dart';
import 'package:iumec/domain/repositories/volunteer_repository.dart';
import 'package:iumec/domain/repositories/volunteering_config_repository.dart';
import 'package:iumec/domain/usecases/get_app_config_usecase.dart';
import 'package:iumec/domain/usecases/get_area_charts_usecase.dart';
import 'package:iumec/domain/usecases/get_churches_usecase.dart';
import 'package:iumec/domain/usecases/get_system_statistics_usecase.dart';
import 'package:iumec/domain/usecases/get_today_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/login_usecase.dart';
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart';
import 'package:iumec/presentation/providers/auth_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_provider.dart';
import 'package:iumec/presentation/providers/events_provider.dart';
import 'package:iumec/presentation/providers/registration_provider.dart';
import 'package:iumec/presentation/providers/statistics_provider.dart';
import 'package:iumec/services/event_api_service.dart';

void main() {
  setUp(() async {
    await GetIt.instance.reset();
    setupDependencies();
  });

  group('Dependency Injection Completeness Tests', () {
    test('External modules and data sources are registered and resolvable', () {
      expect(sl.isRegistered<http.Client>(), isTrue);
      expect(sl.isRegistered<TokenStorage>(), isTrue);
      expect(sl.isRegistered<AppConfigLocalDataSource>(), isTrue);
      expect(sl.isRegistered<AppConfigRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<AppointmentRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<AttendanceRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<AuthRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<ChurchRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<DailyVerseRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<MemberRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<StatisticsRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<VolunteerRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<VolunteeringConfigRemoteDataSource>(), isTrue);
      expect(sl.isRegistered<EventApiService>(), isTrue);
    });

    test('Domain Repository interfaces resolve to their concrete Data implementations', () {
      expect(sl<AppConfigRepository>(), isNotNull);
      expect(sl<ChurchRepository>(), isNotNull);
      expect(sl<MemberRepository>(), isNotNull);
      expect(sl<AppointmentRepository>(), isNotNull);
      expect(sl<AttendanceRepository>(), isNotNull);
      expect(sl<AuthRepository>(), isNotNull);
      expect(sl<StatisticsRepository>(), isNotNull);
      expect(sl<VolunteerRepository>(), isNotNull);
      expect(sl<VolunteeringConfigRepository>(), isNotNull);
      expect(sl<DailyVerseRepository>(), isNotNull);
      expect(sl<DailyVerseVideoCache>(), isNotNull);
    });

    test('UseCases resolve correctly', () {
      expect(sl<GetAppConfigUseCase>(), isNotNull);
      expect(sl<GetChurchesUseCase>(), isNotNull);
      expect(sl<LoginUseCase>(), isNotNull);
      expect(sl<GetSystemStatisticsUseCase>(), isNotNull);
      expect(sl<GetAreaChartsUseCase>(), isNotNull);
      expect(sl<GetTodayDailyVerseUseCase>(), isNotNull);
      expect(sl<RecordDailyVerseViewUseCase>(), isNotNull);
      expect(sl<DailyVerseProvider>(), isNotNull);
      expect(sl<StatisticsProvider>(), isNotNull);
    });

    test('Singletons return identical instances across multiple lookups', () {
      final authProvider1 = sl<AuthProvider>();
      final authProvider2 = sl<AuthProvider>();
      expect(identical(authProvider1, authProvider2), isTrue);

      final appConfigRepo1 = sl<AppConfigRepository>();
      final appConfigRepo2 = sl<AppConfigRepository>();
      expect(identical(appConfigRepo1, appConfigRepo2), isTrue);
    });

    test('Factories return new distinct instances for each lookup', () {
      final regProvider1 = sl<RegistrationProvider>();
      final regProvider2 = sl<RegistrationProvider>();
      expect(identical(regProvider1, regProvider2), isFalse);

      final eventsProvider1 = sl<EventsProvider>();
      final eventsProvider2 = sl<EventsProvider>();
      expect(identical(eventsProvider1, eventsProvider2), isFalse);
    });
  });

  group('Dependency Injection Performance Benchmarks', () {
    test('Benchmark DI Setup Re-initialization Time', () async {
      final stopwatch = Stopwatch()..start();
      await GetIt.instance.reset();
      setupDependencies();
      stopwatch.stop();

      print('⏱️ DI Setup Execution Time: ${stopwatch.elapsedMicroseconds} µs (${stopwatch.elapsedMilliseconds} ms)');
      expect(stopwatch.elapsedMilliseconds, lessThan(500), reason: 'DI setup should be fast and lightweight');
    });

    test('Benchmark Singleton Resolution (10,000 lookups)', () {
      const iterations = 10000;
      final stopwatch = Stopwatch()..start();

      for (var i = 0; i < iterations; i++) {
        final repo = sl<AppConfigRepository>();
        expect(repo, isNotNull);
      }

      stopwatch.stop();
      final totalUs = stopwatch.elapsedMicroseconds;
      final avgNs = (totalUs * 1000) / iterations;

      print('⚡ Singleton Resolution Benchmark ($iterations lookups):');
      print('   Total time: ${totalUs / 1000} ms');
      print('   Average lookup time: ${avgNs.toStringAsFixed(2)} ns/lookup');

      expect(avgNs, lessThan(10000), reason: 'Singleton lookup should execute under 10 µs per call');
    });

    test('Benchmark Factory Resolution (10,000 lookups)', () {
      const iterations = 10000;
      final stopwatch = Stopwatch()..start();

      for (var i = 0; i < iterations; i++) {
        final provider = sl<RegistrationProvider>();
        expect(provider, isNotNull);
      }

      stopwatch.stop();
      final totalUs = stopwatch.elapsedMicroseconds;
      final avgNs = (totalUs * 1000) / iterations;

      print('🏭 Factory Instantiation Benchmark ($iterations lookups):');
      print('   Total time: ${totalUs / 1000} ms');
      print('   Average lookup & creation time: ${avgNs.toStringAsFixed(2)} ns/lookup');

      expect(avgNs, lessThan(50000), reason: 'Factory creation should execute under 50 µs per call');
    });
  });
}

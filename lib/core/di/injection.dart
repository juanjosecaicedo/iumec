import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../data/repositories/appointment_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/church_repository_impl.dart';
import '../../data/repositories/member_repository_impl.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../data/sources/remote/appointment_remote_data_source.dart';
import '../../data/sources/remote/auth_remote_data_source.dart';
import '../../data/sources/remote/church_remote_data_source.dart';
import '../../data/sources/remote/member_remote_data_source.dart';
import '../../data/sources/remote/statistics_remote_data_source.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/church_repository.dart';
import '../../domain/repositories/member_repository.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/create_appointment_usecase.dart';
import '../../domain/usecases/get_appointment_categories_usecase.dart';
import '../../domain/usecases/get_appointment_detail_usecase.dart';
import '../../domain/usecases/get_appointments_paged_usecase.dart';
import '../../domain/usecases/get_available_slots_usecase.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../../domain/usecases/get_churches_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/get_member_statistics_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/lookup_member_usecase.dart';
import '../../domain/usecases/register_member_usecase.dart';
import '../../presentation/providers/appointment_detail_provider.dart';
import '../../presentation/providers/appointment_session_provider.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/my_appointments_provider.dart';
import '../../presentation/providers/new_appointment_provider.dart';
import '../../presentation/providers/registration_provider.dart';
import '../../presentation/providers/statistics_provider.dart';
import '../utils/token_storage.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // HTTP client
  sl.registerLazySingleton<http.Client>(() => http.Client());

  // Token storage (shared by any repository needing the Bearer token)
  sl.registerLazySingleton(() => const TokenStorage());

  // ── Remote data sources ──────────────────────────────────────────────────
  sl.registerLazySingleton(() => ChurchRemoteDataSource(sl()));
  sl.registerLazySingleton(() => MemberRemoteDataSource(sl()));
  sl.registerLazySingleton(() => AppointmentRemoteDataSource(sl()));
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl()));
  sl.registerLazySingleton(() => StatisticsRemoteDataSource(sl()));

  // ── Repository implementations ───────────────────────────────────────────
  sl.registerLazySingleton<ChurchRepository>(() => ChurchRepositoryImpl(sl()));
  sl.registerLazySingleton<MemberRepository>(() => MemberRepositoryImpl(sl()));
  sl.registerLazySingleton<AppointmentRepository>(
      () => AppointmentRepositoryImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton<StatisticsRepository>(
      () => StatisticsRepositoryImpl(sl(), sl()));

  // ── Use cases ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetChurchesUseCase(sl()));
  sl.registerLazySingleton(() => GetChurchesPagedUseCase(sl()));
  sl.registerLazySingleton(() => RegisterMemberUseCase(sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetMemberStatisticsUseCase(sl()));

  sl.registerLazySingleton(() => LookupMemberUseCase(sl()));
  sl.registerLazySingleton(() => GetAppointmentsPagedUseCase(sl()));
  sl.registerLazySingleton(() => GetAppointmentDetailUseCase(sl()));
  sl.registerLazySingleton(() => CreateAppointmentUseCase(sl()));
  sl.registerLazySingleton(() => CancelAppointmentUseCase(sl()));
  sl.registerLazySingleton(() => GetAppointmentCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => GetAvailableSlotsUseCase(sl()));

  // ── Providers ────────────────────────────────────────────────────────────
  // ChurchesProvider: singleton (loaded once across all screens)
  sl.registerLazySingleton(() => ChurchesProvider(sl()));

  // RegistrationProvider: factory (fresh per screen)
  sl.registerFactory(() => RegistrationProvider(sl()));

  // Appointments: session + list are singletons (survive tab switches)
  sl.registerLazySingleton(() => AppointmentSessionProvider(sl()));
  sl.registerLazySingleton(() => MyAppointmentsProvider(sl()));

  // Per-screen appointment providers
  sl.registerFactory(() => AppointmentDetailProvider(sl(), sl()));
  sl.registerFactory(() => NewAppointmentProvider(sl(), sl(), sl()));

  // AuthProvider: singleton (session state survives across the whole app)
  sl.registerLazySingleton(() => AuthProvider(sl(), sl(), sl()));

  // StatisticsProvider: factory (fresh per Home screen mount)
  sl.registerFactory(() => StatisticsProvider(sl()));
}

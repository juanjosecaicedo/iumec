import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../services/event_api_service.dart';
import '../../presentation/providers/events_provider.dart';
import '../../presentation/providers/my_event_registrations_provider.dart';
import '../../data/repositories/app_config_repository_impl.dart';
import '../../data/repositories/appointment_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/church_repository_impl.dart';
import '../../data/repositories/member_repository_impl.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../data/sources/local/app_config_local_data_source.dart';
import '../../data/sources/remote/app_config_remote_data_source.dart';
import '../../data/sources/remote/appointment_remote_data_source.dart';
import '../../data/sources/remote/attendance_remote_data_source.dart';
import '../../data/sources/remote/auth_remote_data_source.dart';
import '../../data/sources/remote/church_remote_data_source.dart';
import '../../data/sources/remote/member_remote_data_source.dart';
import '../../data/sources/remote/statistics_remote_data_source.dart';
import '../../data/sources/remote/volunteer_remote_data_source.dart';
import '../../data/sources/remote/volunteering_config_remote_data_source.dart';
import '../../data/repositories/volunteer_repository_impl.dart';
import '../../data/repositories/volunteering_config_repository_impl.dart';
import '../../domain/repositories/app_config_repository.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/church_repository.dart';
import '../../domain/repositories/member_repository.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/repositories/volunteer_repository.dart';
import '../../domain/repositories/volunteering_config_repository.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/cancel_volunteer_enrollment_usecase.dart';
import '../../domain/usecases/create_appointment_usecase.dart';
import '../../domain/usecases/create_attendance_usecase.dart';
import '../../domain/usecases/create_volunteer_enrollment_usecase.dart';
import '../../domain/usecases/get_app_config_usecase.dart';
import '../../domain/usecases/get_appointment_categories_usecase.dart';
import '../../domain/usecases/get_appointment_detail_usecase.dart';
import '../../domain/usecases/get_appointments_paged_usecase.dart';
import '../../domain/usecases/get_attendance_detail_usecase.dart';
import '../../domain/usecases/get_attendances_paged_usecase.dart';
import '../../domain/usecases/get_available_slots_usecase.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../../domain/usecases/get_churches_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/get_member_statistics_usecase.dart';
import '../../domain/usecases/get_pending_events_usecase.dart';
import '../../domain/usecases/get_pending_services_usecase.dart';
import '../../domain/usecases/get_volunteer_enrollments_paged_usecase.dart';
import '../../domain/usecases/get_volunteer_opportunities_paged_usecase.dart';
import '../../domain/usecases/get_volunteer_opportunity_detail_usecase.dart';
import '../../domain/usecases/get_volunteering_config_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/lookup_member_usecase.dart';
import '../../domain/usecases/register_member_usecase.dart';
import '../../presentation/providers/app_config_provider.dart';
import '../../presentation/providers/appointment_detail_provider.dart';
import '../../presentation/providers/attendance_detail_provider.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/member_session_provider.dart';
import '../../presentation/providers/my_appointments_provider.dart';
import '../../presentation/providers/my_attendances_provider.dart';
import '../../presentation/providers/my_volunteer_enrollments_provider.dart';
import '../../presentation/providers/new_appointment_provider.dart';
import '../../presentation/providers/pending_attendance_provider.dart';
import '../../presentation/providers/registration_provider.dart';
import '../../presentation/providers/statistics_provider.dart';
import '../../presentation/providers/volunteer_opportunities_provider.dart';
import '../../presentation/providers/volunteer_opportunity_detail_provider.dart';
import '../../presentation/providers/volunteering_config_provider.dart';
import '../utils/token_storage.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // HTTP client
  sl.registerLazySingleton<http.Client>(() => http.Client());

  // Token storage (shared by any repository needing the Bearer token)
  sl.registerLazySingleton(() => const TokenStorage());

  // ── Local data sources ───────────────────────────────────────────────────
  sl.registerLazySingleton(() => const AppConfigLocalDataSource());

  // Remote data sources & services
  sl.registerLazySingleton(() => EventApiService(sl()));
  sl.registerLazySingleton(() => AppConfigRemoteDataSource(sl()));
  sl.registerLazySingleton(() => ChurchRemoteDataSource(sl()));
  sl.registerLazySingleton(() => MemberRemoteDataSource(sl()));
  sl.registerLazySingleton(() => AppointmentRemoteDataSource(sl()));
  sl.registerLazySingleton(() => AttendanceRemoteDataSource(sl()));
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl()));
  sl.registerLazySingleton(() => StatisticsRemoteDataSource(sl()));
  sl.registerLazySingleton(() => VolunteerRemoteDataSource(sl()));
  sl.registerLazySingleton(() => VolunteeringConfigRemoteDataSource(sl()));

  // ── Repository implementations ───────────────────────────────────────────
  sl.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ChurchRepository>(() => ChurchRepositoryImpl(sl()));
  sl.registerLazySingleton<MemberRepository>(() => MemberRepositoryImpl(sl()));
  sl.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<StatisticsRepository>(
    () => StatisticsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<VolunteerRepository>(
    () => VolunteerRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<VolunteeringConfigRepository>(
    () => VolunteeringConfigRepositoryImpl(sl()),
  );

  // ── Use cases ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetAppConfigUseCase(sl()));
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

  sl.registerLazySingleton(() => GetPendingEventsUseCase(sl()));
  sl.registerLazySingleton(() => GetPendingServicesUseCase(sl()));
  sl.registerLazySingleton(() => GetAttendancesPagedUseCase(sl()));
  sl.registerLazySingleton(() => GetAttendanceDetailUseCase(sl()));
  sl.registerLazySingleton(() => CreateAttendanceUseCase(sl()));

  sl.registerLazySingleton(() => GetVolunteerOpportunitiesPagedUseCase(sl()));
  sl.registerLazySingleton(() => GetVolunteerOpportunityDetailUseCase(sl()));
  sl.registerLazySingleton(() => GetVolunteerEnrollmentsPagedUseCase(sl()));
  sl.registerLazySingleton(() => CreateVolunteerEnrollmentUseCase(sl()));
  sl.registerLazySingleton(() => CancelVolunteerEnrollmentUseCase(sl()));
  sl.registerLazySingleton(() => GetVolunteeringConfigUseCase(sl()));

  // ── Providers ────────────────────────────────────────────────────────────
  // AppConfigProvider: singleton (app-wide configuration, loaded once)
  sl.registerLazySingleton(() => AppConfigProvider(sl()));

  // ChurchesProvider: singleton (loaded once across all screens)
  sl.registerLazySingleton(() => ChurchesProvider(sl()));

  // RegistrationProvider: factory (fresh per screen)
  sl.registerFactory(() => RegistrationProvider(sl()));

  // Shared member identification session: used by both the appointments and
  // attendance tabs so identifying once carries over to the other.
  sl.registerLazySingleton(() => MemberSessionProvider(sl()));

  // Appointments: list is a singleton (survives tab switches)
  sl.registerLazySingleton(() => MyAppointmentsProvider(sl()));

  // Per-screen appointment providers
  sl.registerFactory(() => AppointmentDetailProvider(sl(), sl()));
  sl.registerFactory(() => NewAppointmentProvider(sl(), sl(), sl()));

  // Attendance: list is a singleton (survives tab switches)
  sl.registerLazySingleton(() => MyAttendancesProvider(sl()));

  // Event Registrations: per screen/tab provider
  sl.registerFactory(() => MyEventRegistrationsProvider(sl()));

  // Per-screen attendance providers
  sl.registerFactory(() => AttendanceDetailProvider(sl()));
  sl.registerFactory(() => PendingAttendanceProvider(sl(), sl(), sl()));

  // AuthProvider: singleton (session state survives across the whole app)
  sl.registerLazySingleton(() => AuthProvider(sl(), sl(), sl()));

  // StatisticsProvider: factory (fresh per Home screen mount)
  sl.registerFactory(() => StatisticsProvider(sl()));

  // VolunteeringConfigProvider: singleton (in-memory, short-TTL config
  // gate loaded at boot and refreshed on re-entering the Voluntariado tab)
  sl.registerLazySingleton(() => VolunteeringConfigProvider(sl()));

  // Volunteer opportunities/enrollments: singletons (survive tab switches)
  sl.registerLazySingleton(() => VolunteerOpportunitiesProvider(sl()));
  sl.registerLazySingleton(() => MyVolunteerEnrollmentsProvider(sl(), sl()));

  // Per-screen volunteer opportunity detail provider
  sl.registerFactory(() => VolunteerOpportunityDetailProvider(sl(), sl()));

  // Events & Inscriptions provider
  sl.registerFactory(() => EventsProvider(sl()));
}

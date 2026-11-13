// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:iumec/core/di/register_module.dart' as _i152;
import 'package:iumec/core/services/push_notification_service.dart' as _i1052;
import 'package:iumec/core/utils/token_storage.dart' as _i1051;
import 'package:iumec/data/repositories/app_config_repository_impl.dart'
    as _i487;
import 'package:iumec/data/repositories/app_settings_repository_impl.dart'
    as _i334;
import 'package:iumec/data/repositories/appointment_repository_impl.dart'
    as _i799;
import 'package:iumec/data/repositories/attendance_repository_impl.dart'
    as _i845;
import 'package:iumec/data/repositories/auth_repository_impl.dart' as _i244;
import 'package:iumec/data/repositories/church_repository_impl.dart' as _i18;
import 'package:iumec/data/repositories/daily_verse_repository_impl.dart'
    as _i149;
import 'package:iumec/data/repositories/member_repository_impl.dart' as _i165;
import 'package:iumec/data/repositories/news_repository_impl.dart' as _i348;
import 'package:iumec/data/repositories/push_notification_repository_impl.dart'
    as _i909;
import 'package:iumec/data/repositories/statistics_repository_impl.dart'
    as _i211;
import 'package:iumec/data/repositories/volunteer_repository_impl.dart'
    as _i355;
import 'package:iumec/data/repositories/volunteering_config_repository_impl.dart'
    as _i219;
import 'package:iumec/data/sources/local/app_config_local_data_source.dart'
    as _i43;
import 'package:iumec/data/sources/local/app_settings_local_data_source.dart'
    as _i727;
import 'package:iumec/data/sources/local/daily_verse_video_cache_impl.dart'
    as _i26;
import 'package:iumec/data/sources/remote/app_config_remote_data_source.dart'
    as _i273;
import 'package:iumec/data/sources/remote/appointment_remote_data_source.dart'
    as _i98;
import 'package:iumec/data/sources/remote/attendance_remote_data_source.dart'
    as _i890;
import 'package:iumec/data/sources/remote/auth_remote_data_source.dart'
    as _i745;
import 'package:iumec/data/sources/remote/church_remote_data_source.dart'
    as _i175;
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart'
    as _i178;
import 'package:iumec/data/sources/remote/member_remote_data_source.dart'
    as _i390;
import 'package:iumec/data/sources/remote/news_remote_data_source.dart'
    as _i424;
import 'package:iumec/data/sources/remote/push_notification_remote_data_source.dart'
    as _i259;
import 'package:iumec/data/sources/remote/statistics_remote_data_source.dart'
    as _i905;
import 'package:iumec/data/sources/remote/volunteer_remote_data_source.dart'
    as _i538;
import 'package:iumec/data/sources/remote/volunteering_config_remote_data_source.dart'
    as _i772;
import 'package:iumec/domain/repositories/app_config_repository.dart' as _i539;
import 'package:iumec/domain/repositories/app_settings_repository.dart'
    as _i341;
import 'package:iumec/domain/repositories/appointment_repository.dart' as _i837;
import 'package:iumec/domain/repositories/attendance_repository.dart' as _i614;
import 'package:iumec/domain/repositories/auth_repository.dart' as _i8;
import 'package:iumec/domain/repositories/church_repository.dart' as _i636;
import 'package:iumec/domain/repositories/daily_verse_repository.dart' as _i563;
import 'package:iumec/domain/repositories/daily_verse_video_cache.dart'
    as _i918;
import 'package:iumec/domain/repositories/member_repository.dart' as _i210;
import 'package:iumec/domain/repositories/news_repository.dart' as _i1039;
import 'package:iumec/domain/repositories/push_notification_repository.dart'
    as _i258;
import 'package:iumec/domain/repositories/statistics_repository.dart' as _i1000;
import 'package:iumec/domain/repositories/volunteer_repository.dart' as _i1056;
import 'package:iumec/domain/repositories/volunteering_config_repository.dart'
    as _i261;
import 'package:iumec/domain/usecases/cancel_appointment_usecase.dart' as _i280;
import 'package:iumec/domain/usecases/cancel_volunteer_enrollment_usecase.dart'
    as _i15;
import 'package:iumec/domain/usecases/create_appointment_usecase.dart' as _i484;
import 'package:iumec/domain/usecases/create_attendance_usecase.dart' as _i429;
import 'package:iumec/domain/usecases/create_volunteer_enrollment_usecase.dart'
    as _i375;
import 'package:iumec/domain/usecases/get_app_config_usecase.dart' as _i457;
import 'package:iumec/domain/usecases/get_app_settings_usecase.dart' as _i199;
import 'package:iumec/domain/usecases/get_appointment_categories_usecase.dart'
    as _i510;
import 'package:iumec/domain/usecases/get_appointment_detail_usecase.dart'
    as _i572;
import 'package:iumec/domain/usecases/get_appointments_paged_usecase.dart'
    as _i615;
import 'package:iumec/domain/usecases/get_area_charts_usecase.dart' as _i587;
import 'package:iumec/domain/usecases/get_attendance_detail_usecase.dart'
    as _i933;
import 'package:iumec/domain/usecases/get_attendances_paged_usecase.dart'
    as _i906;
import 'package:iumec/domain/usecases/get_available_slots_usecase.dart'
    as _i528;
import 'package:iumec/domain/usecases/get_cached_daily_verse_video_usecase.dart'
    as _i87;
import 'package:iumec/domain/usecases/get_church_planning_usecase.dart'
    as _i321;
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart' as _i924;
import 'package:iumec/domain/usecases/get_churches_usecase.dart' as _i70;
import 'package:iumec/domain/usecases/get_current_user_usecase.dart' as _i227;
import 'package:iumec/domain/usecases/get_member_statistics_usecase.dart'
    as _i504;
import 'package:iumec/domain/usecases/get_news_detail_usecase.dart' as _i238;
import 'package:iumec/domain/usecases/get_news_paged_usecase.dart' as _i502;
import 'package:iumec/domain/usecases/get_pending_events_usecase.dart' as _i333;
import 'package:iumec/domain/usecases/get_pending_services_usecase.dart'
    as _i940;
import 'package:iumec/domain/usecases/get_system_statistics_usecase.dart'
    as _i1019;
import 'package:iumec/domain/usecases/get_today_daily_verse_usecase.dart'
    as _i962;
import 'package:iumec/domain/usecases/get_volunteer_enrollments_paged_usecase.dart'
    as _i19;
import 'package:iumec/domain/usecases/get_volunteer_opportunities_paged_usecase.dart'
    as _i628;
import 'package:iumec/domain/usecases/get_volunteer_opportunity_detail_usecase.dart'
    as _i859;
import 'package:iumec/domain/usecases/get_volunteering_config_usecase.dart'
    as _i84;
import 'package:iumec/domain/usecases/login_usecase.dart' as _i303;
import 'package:iumec/domain/usecases/logout_usecase.dart' as _i1055;
import 'package:iumec/domain/usecases/lookup_member_usecase.dart' as _i406;
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart'
    as _i721;
import 'package:iumec/domain/usecases/register_device_token_usecase.dart'
    as _i590;
import 'package:iumec/domain/usecases/register_member_usecase.dart' as _i726;
import 'package:iumec/domain/usecases/save_language_code_usecase.dart' as _i3;
import 'package:iumec/domain/usecases/save_theme_mode_usecase.dart' as _i963;
import 'package:iumec/domain/usecases/unregister_device_token_usecase.dart'
    as _i411;
import 'package:iumec/domain/usecases/verify_2fa_usecase.dart' as _i316;
import 'package:iumec/presentation/providers/app_config_provider.dart' as _i159;
import 'package:iumec/presentation/providers/app_settings_provider.dart'
    as _i339;
import 'package:iumec/presentation/providers/appointment_detail_provider.dart'
    as _i604;
import 'package:iumec/presentation/providers/attendance_detail_provider.dart'
    as _i2;
import 'package:iumec/presentation/providers/auth_provider.dart' as _i643;
import 'package:iumec/presentation/providers/church_planning_provider.dart'
    as _i482;
import 'package:iumec/presentation/providers/church_selector_provider.dart'
    as _i786;
import 'package:iumec/presentation/providers/churches_provider.dart' as _i910;
import 'package:iumec/presentation/providers/daily_verse_provider.dart'
    as _i477;
import 'package:iumec/presentation/providers/events_provider.dart' as _i540;
import 'package:iumec/presentation/providers/member_session_provider.dart'
    as _i23;
import 'package:iumec/presentation/providers/my_appointments_provider.dart'
    as _i97;
import 'package:iumec/presentation/providers/my_attendances_provider.dart'
    as _i362;
import 'package:iumec/presentation/providers/my_event_registrations_provider.dart'
    as _i465;
import 'package:iumec/presentation/providers/my_volunteer_enrollments_provider.dart'
    as _i207;
import 'package:iumec/presentation/providers/new_appointment_provider.dart'
    as _i11;
import 'package:iumec/presentation/providers/news_detail_provider.dart' as _i44;
import 'package:iumec/presentation/providers/news_provider.dart' as _i213;
import 'package:iumec/presentation/providers/pending_attendance_provider.dart'
    as _i580;
import 'package:iumec/presentation/providers/registration_provider.dart'
    as _i603;
import 'package:iumec/presentation/providers/statistics_provider.dart'
    as _i1030;
import 'package:iumec/presentation/providers/volunteer_opportunities_provider.dart'
    as _i1001;
import 'package:iumec/presentation/providers/volunteer_opportunity_detail_provider.dart'
    as _i691;
import 'package:iumec/presentation/providers/volunteering_config_provider.dart'
    as _i916;
import 'package:iumec/services/event_api_service.dart' as _i179;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i1051.TokenStorage>(() => const _i1051.TokenStorage());
    gh.lazySingleton<_i43.AppConfigLocalDataSource>(
      () => const _i43.AppConfigLocalDataSource(),
    );
    gh.lazySingleton<_i727.AppSettingsLocalDataSource>(
      () => const _i727.AppSettingsLocalDataSource(),
    );
    gh.lazySingleton<_i918.DailyVerseVideoCache>(
      () => const _i26.DailyVerseVideoCacheImpl(),
    );
    gh.lazySingleton<_i273.AppConfigRemoteDataSource>(
      () => _i273.AppConfigRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i98.AppointmentRemoteDataSource>(
      () => _i98.AppointmentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i890.AttendanceRemoteDataSource>(
      () => _i890.AttendanceRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i745.AuthRemoteDataSource>(
      () => _i745.AuthRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i175.ChurchRemoteDataSource>(
      () => _i175.ChurchRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i178.DailyVerseRemoteDataSource>(
      () => _i178.DailyVerseRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i390.MemberRemoteDataSource>(
      () => _i390.MemberRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i424.NewsRemoteDataSource>(
      () => _i424.NewsRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i259.PushNotificationRemoteDataSource>(
      () => _i259.PushNotificationRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i905.StatisticsRemoteDataSource>(
      () => _i905.StatisticsRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i538.VolunteerRemoteDataSource>(
      () => _i538.VolunteerRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i772.VolunteeringConfigRemoteDataSource>(
      () => _i772.VolunteeringConfigRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i179.EventApiService>(
      () => _i179.EventApiService(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i1039.NewsRepository>(
      () => _i348.NewsRepositoryImpl(gh<_i424.NewsRemoteDataSource>()),
    );
    gh.lazySingleton<_i1000.StatisticsRepository>(
      () => _i211.StatisticsRepositoryImpl(
        gh<_i905.StatisticsRemoteDataSource>(),
        gh<_i1051.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i614.AttendanceRepository>(
      () => _i845.AttendanceRepositoryImpl(
        gh<_i890.AttendanceRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i341.AppSettingsRepository>(
      () => _i334.AppSettingsRepositoryImpl(
        gh<_i727.AppSettingsLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i8.AuthRepository>(
      () => _i244.AuthRepositoryImpl(
        gh<_i745.AuthRemoteDataSource>(),
        gh<_i1051.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i261.VolunteeringConfigRepository>(
      () => _i219.VolunteeringConfigRepositoryImpl(
        gh<_i772.VolunteeringConfigRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i1056.VolunteerRepository>(
      () =>
          _i355.VolunteerRepositoryImpl(gh<_i538.VolunteerRemoteDataSource>()),
    );
    gh.lazySingleton<_i210.MemberRepository>(
      () => _i165.MemberRepositoryImpl(
        gh<_i390.MemberRemoteDataSource>(),
        gh<_i1051.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i587.GetAreaChartsUseCase>(
      () => _i587.GetAreaChartsUseCase(gh<_i1000.StatisticsRepository>()),
    );
    gh.lazySingleton<_i504.GetMemberStatisticsUseCase>(
      () => _i504.GetMemberStatisticsUseCase(gh<_i1000.StatisticsRepository>()),
    );
    gh.lazySingleton<_i1019.GetSystemStatisticsUseCase>(
      () =>
          _i1019.GetSystemStatisticsUseCase(gh<_i1000.StatisticsRepository>()),
    );
    gh.lazySingleton<_i15.CancelVolunteerEnrollmentUseCase>(
      () => _i15.CancelVolunteerEnrollmentUseCase(
        gh<_i1056.VolunteerRepository>(),
      ),
    );
    gh.lazySingleton<_i375.CreateVolunteerEnrollmentUseCase>(
      () => _i375.CreateVolunteerEnrollmentUseCase(
        gh<_i1056.VolunteerRepository>(),
      ),
    );
    gh.lazySingleton<_i19.GetVolunteerEnrollmentsPagedUseCase>(
      () => _i19.GetVolunteerEnrollmentsPagedUseCase(
        gh<_i1056.VolunteerRepository>(),
      ),
    );
    gh.lazySingleton<_i628.GetVolunteerOpportunitiesPagedUseCase>(
      () => _i628.GetVolunteerOpportunitiesPagedUseCase(
        gh<_i1056.VolunteerRepository>(),
      ),
    );
    gh.lazySingleton<_i859.GetVolunteerOpportunityDetailUseCase>(
      () => _i859.GetVolunteerOpportunityDetailUseCase(
        gh<_i1056.VolunteerRepository>(),
      ),
    );
    gh.lazySingleton<_i87.GetCachedDailyVerseVideoUseCase>(
      () => _i87.GetCachedDailyVerseVideoUseCase(
        gh<_i918.DailyVerseVideoCache>(),
      ),
    );
    gh.lazySingleton<_i199.GetAppSettingsUseCase>(
      () => _i199.GetAppSettingsUseCase(gh<_i341.AppSettingsRepository>()),
    );
    gh.lazySingleton<_i3.SaveLanguageCodeUseCase>(
      () => _i3.SaveLanguageCodeUseCase(gh<_i341.AppSettingsRepository>()),
    );
    gh.lazySingleton<_i963.SaveThemeModeUseCase>(
      () => _i963.SaveThemeModeUseCase(gh<_i341.AppSettingsRepository>()),
    );
    gh.lazySingleton<_i539.AppConfigRepository>(
      () => _i487.AppConfigRepositoryImpl(
        gh<_i273.AppConfigRemoteDataSource>(),
        gh<_i43.AppConfigLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i457.GetAppConfigUseCase>(
      () => _i457.GetAppConfigUseCase(gh<_i539.AppConfigRepository>()),
    );
    gh.lazySingleton<_i837.AppointmentRepository>(
      () => _i799.AppointmentRepositoryImpl(
        gh<_i98.AppointmentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i563.DailyVerseRepository>(
      () => _i149.DailyVerseRepositoryImpl(
        gh<_i178.DailyVerseRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i207.MyVolunteerEnrollmentsProvider>(
      () => _i207.MyVolunteerEnrollmentsProvider(
        gh<_i19.GetVolunteerEnrollmentsPagedUseCase>(),
        gh<_i15.CancelVolunteerEnrollmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i159.AppConfigProvider>(
      () => _i159.AppConfigProvider(gh<_i457.GetAppConfigUseCase>()),
    );
    gh.lazySingleton<_i84.GetVolunteeringConfigUseCase>(
      () => _i84.GetVolunteeringConfigUseCase(
        gh<_i261.VolunteeringConfigRepository>(),
      ),
    );
    gh.lazySingleton<_i238.GetNewsDetailUseCase>(
      () => _i238.GetNewsDetailUseCase(gh<_i1039.NewsRepository>()),
    );
    gh.lazySingleton<_i502.GetNewsPagedUseCase>(
      () => _i502.GetNewsPagedUseCase(gh<_i1039.NewsRepository>()),
    );
    gh.lazySingleton<_i726.RegisterMemberUseCase>(
      () => _i726.RegisterMemberUseCase(gh<_i210.MemberRepository>()),
    );
    gh.lazySingleton<_i339.AppSettingsProvider>(
      () => _i339.AppSettingsProvider(
        gh<_i199.GetAppSettingsUseCase>(),
        gh<_i963.SaveThemeModeUseCase>(),
        gh<_i3.SaveLanguageCodeUseCase>(),
      ),
    );
    gh.lazySingleton<_i258.PushNotificationRepository>(
      () => _i909.PushNotificationRepositoryImpl(
        gh<_i259.PushNotificationRemoteDataSource>(),
      ),
    );
    gh.factory<_i1030.StatisticsProvider>(
      () => _i1030.StatisticsProvider(
        gh<_i1019.GetSystemStatisticsUseCase>(),
        gh<_i587.GetAreaChartsUseCase>(),
      ),
    );
    gh.factory<_i691.VolunteerOpportunityDetailProvider>(
      () => _i691.VolunteerOpportunityDetailProvider(
        gh<_i859.GetVolunteerOpportunityDetailUseCase>(),
        gh<_i375.CreateVolunteerEnrollmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i636.ChurchRepository>(
      () => _i18.ChurchRepositoryImpl(gh<_i175.ChurchRemoteDataSource>()),
    );
    gh.lazySingleton<_i429.CreateAttendanceUseCase>(
      () => _i429.CreateAttendanceUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i933.GetAttendanceDetailUseCase>(
      () => _i933.GetAttendanceDetailUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i906.GetAttendancesPagedUseCase>(
      () => _i906.GetAttendancesPagedUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i333.GetPendingEventsUseCase>(
      () => _i333.GetPendingEventsUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i940.GetPendingServicesUseCase>(
      () => _i940.GetPendingServicesUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.factory<_i2.AttendanceDetailProvider>(
      () =>
          _i2.AttendanceDetailProvider(gh<_i933.GetAttendanceDetailUseCase>()),
    );
    gh.lazySingleton<_i362.MyAttendancesProvider>(
      () => _i362.MyAttendancesProvider(gh<_i906.GetAttendancesPagedUseCase>()),
    );
    gh.factory<_i540.EventsProvider>(
      () => _i540.EventsProvider(gh<_i179.EventApiService>()),
    );
    gh.factory<_i465.MyEventRegistrationsProvider>(
      () => _i465.MyEventRegistrationsProvider(gh<_i179.EventApiService>()),
    );
    gh.lazySingleton<_i280.CancelAppointmentUseCase>(
      () => _i280.CancelAppointmentUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i484.CreateAppointmentUseCase>(
      () => _i484.CreateAppointmentUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i510.GetAppointmentCategoriesUseCase>(
      () => _i510.GetAppointmentCategoriesUseCase(
        gh<_i837.AppointmentRepository>(),
      ),
    );
    gh.lazySingleton<_i572.GetAppointmentDetailUseCase>(
      () =>
          _i572.GetAppointmentDetailUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i615.GetAppointmentsPagedUseCase>(
      () =>
          _i615.GetAppointmentsPagedUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i528.GetAvailableSlotsUseCase>(
      () => _i528.GetAvailableSlotsUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i406.LookupMemberUseCase>(
      () => _i406.LookupMemberUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i1001.VolunteerOpportunitiesProvider>(
      () => _i1001.VolunteerOpportunitiesProvider(
        gh<_i628.GetVolunteerOpportunitiesPagedUseCase>(),
      ),
    );
    gh.factory<_i603.RegistrationProvider>(
      () => _i603.RegistrationProvider(gh<_i726.RegisterMemberUseCase>()),
    );
    gh.lazySingleton<_i227.GetCurrentUserUseCase>(
      () => _i227.GetCurrentUserUseCase(gh<_i8.AuthRepository>()),
    );
    gh.lazySingleton<_i303.LoginUseCase>(
      () => _i303.LoginUseCase(gh<_i8.AuthRepository>()),
    );
    gh.lazySingleton<_i1055.LogoutUseCase>(
      () => _i1055.LogoutUseCase(gh<_i8.AuthRepository>()),
    );
    gh.lazySingleton<_i316.Verify2FaUseCase>(
      () => _i316.Verify2FaUseCase(gh<_i8.AuthRepository>()),
    );
    gh.factory<_i44.NewsDetailProvider>(
      () => _i44.NewsDetailProvider(gh<_i238.GetNewsDetailUseCase>()),
    );
    gh.lazySingleton<_i916.VolunteeringConfigProvider>(
      () => _i916.VolunteeringConfigProvider(
        gh<_i84.GetVolunteeringConfigUseCase>(),
      ),
    );
    gh.lazySingleton<_i590.RegisterDeviceTokenUseCase>(
      () => _i590.RegisterDeviceTokenUseCase(
        gh<_i258.PushNotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i411.UnregisterDeviceTokenUseCase>(
      () => _i411.UnregisterDeviceTokenUseCase(
        gh<_i258.PushNotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i962.GetTodayDailyVerseUseCase>(
      () => _i962.GetTodayDailyVerseUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.lazySingleton<_i721.RecordDailyVerseViewUseCase>(
      () => _i721.RecordDailyVerseViewUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.factory<_i11.NewAppointmentProvider>(
      () => _i11.NewAppointmentProvider(
        gh<_i484.CreateAppointmentUseCase>(),
        gh<_i510.GetAppointmentCategoriesUseCase>(),
        gh<_i528.GetAvailableSlotsUseCase>(),
      ),
    );
    gh.lazySingleton<_i321.GetChurchPlanningUseCase>(
      () => _i321.GetChurchPlanningUseCase(gh<_i636.ChurchRepository>()),
    );
    gh.lazySingleton<_i924.GetChurchesPagedUseCase>(
      () => _i924.GetChurchesPagedUseCase(gh<_i636.ChurchRepository>()),
    );
    gh.lazySingleton<_i70.GetChurchesUseCase>(
      () => _i70.GetChurchesUseCase(gh<_i636.ChurchRepository>()),
    );
    gh.factory<_i604.AppointmentDetailProvider>(
      () => _i604.AppointmentDetailProvider(
        gh<_i572.GetAppointmentDetailUseCase>(),
        gh<_i280.CancelAppointmentUseCase>(),
      ),
    );
    gh.factory<_i580.PendingAttendanceProvider>(
      () => _i580.PendingAttendanceProvider(
        gh<_i333.GetPendingEventsUseCase>(),
        gh<_i940.GetPendingServicesUseCase>(),
        gh<_i429.CreateAttendanceUseCase>(),
      ),
    );
    gh.lazySingleton<_i1052.PushNotificationService>(
      () => _i1052.PushNotificationService(
        gh<_i590.RegisterDeviceTokenUseCase>(),
        gh<_i411.UnregisterDeviceTokenUseCase>(),
      ),
    );
    gh.lazySingleton<_i213.NewsProvider>(
      () => _i213.NewsProvider(gh<_i502.GetNewsPagedUseCase>()),
    );
    gh.lazySingleton<_i97.MyAppointmentsProvider>(
      () =>
          _i97.MyAppointmentsProvider(gh<_i615.GetAppointmentsPagedUseCase>()),
    );
    gh.lazySingleton<_i477.DailyVerseProvider>(
      () => _i477.DailyVerseProvider(
        gh<_i962.GetTodayDailyVerseUseCase>(),
        gh<_i721.RecordDailyVerseViewUseCase>(),
        gh<_i87.GetCachedDailyVerseVideoUseCase>(),
      ),
    );
    gh.lazySingleton<_i643.AuthProvider>(
      () => _i643.AuthProvider(
        gh<_i303.LoginUseCase>(),
        gh<_i227.GetCurrentUserUseCase>(),
        gh<_i1055.LogoutUseCase>(),
        gh<_i316.Verify2FaUseCase>(),
      ),
    );
    gh.lazySingleton<_i910.ChurchesProvider>(
      () => _i910.ChurchesProvider(gh<_i70.GetChurchesUseCase>()),
    );
    gh.lazySingleton<_i23.MemberSessionProvider>(
      () => _i23.MemberSessionProvider(
        gh<_i406.LookupMemberUseCase>(),
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.factory<_i482.ChurchPlanningProvider>(
      () => _i482.ChurchPlanningProvider(gh<_i321.GetChurchPlanningUseCase>()),
    );
    gh.factory<_i786.ChurchSelectorProvider>(
      () => _i786.ChurchSelectorProvider(gh<_i924.GetChurchesPagedUseCase>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i152.RegisterModule {}

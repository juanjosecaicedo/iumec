// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:iumec/data/sources/remote/course_assessment_remote_data_source.dart'
    as _i4001;
import 'package:iumec/data/sources/remote/lesson_comment_remote_data_source.dart'
    as _i4002;
import 'package:iumec/domain/repositories/course_assessment_repository.dart'
    as _i4003;
import 'package:iumec/data/repositories/course_assessment_repository_impl.dart'
    as _i4004;
import 'package:iumec/domain/repositories/lesson_comment_repository.dart'
    as _i4005;
import 'package:iumec/data/repositories/lesson_comment_repository_impl.dart'
    as _i4006;
import 'package:iumec/domain/usecases/start_assessment_attempt_usecase.dart'
    as _i4007;
import 'package:iumec/domain/usecases/submit_assessment_attempt_usecase.dart'
    as _i4008;
import 'package:iumec/domain/usecases/get_assessment_result_usecase.dart'
    as _i4009;
import 'package:iumec/domain/usecases/get_lesson_comments_usecase.dart'
    as _i4010;
import 'package:iumec/domain/usecases/post_lesson_comment_usecase.dart'
    as _i4011;
import 'package:iumec/domain/usecases/update_lesson_comment_usecase.dart'
    as _i4012;
import 'package:iumec/domain/usecases/delete_lesson_comment_usecase.dart'
    as _i4013;
import 'package:iumec/domain/usecases/resolve_lesson_comment_usecase.dart'
    as _i4014;
import 'package:iumec/presentation/providers/assessment_attempt_provider.dart'
    as _i4015;
import 'package:iumec/presentation/providers/lesson_discussion_provider.dart'
    as _i4016;
import 'package:iumec/data/sources/remote/daily_challenge_remote_data_source.dart'
    as _i3001;
import 'package:iumec/domain/repositories/daily_challenge_repository.dart'
    as _i3002;
import 'package:iumec/data/repositories/daily_challenge_repository_impl.dart'
    as _i3003;
import 'package:iumec/domain/usecases/get_daily_challenge_today_usecase.dart'
    as _i3004;
import 'package:iumec/domain/usecases/get_daily_challenge_stats_usecase.dart'
    as _i3005;
import 'package:iumec/domain/usecases/submit_daily_challenge_answer_usecase.dart'
    as _i3006;
import 'package:iumec/domain/usecases/get_daily_challenge_ranking_usecase.dart'
    as _i3007;
import 'package:iumec/domain/usecases/get_daily_challenge_history_usecase.dart'
    as _i3008;
import 'package:iumec/domain/usecases/get_daily_challenge_question_usecase.dart'
    as _i3009;
import 'package:iumec/presentation/providers/daily_challenge_provider.dart'
    as _i3010;
import 'package:iumec/presentation/providers/daily_challenge_extras_provider.dart'
    as _i3011;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:iumec/core/di/register_module.dart' as _i152;
import 'package:iumec/core/services/in_app_update_service.dart' as _i248;
import 'package:iumec/core/services/daily_content_refresh_service.dart'
    as _i3012;
import 'package:iumec/core/services/notification_navigation_service.dart'
    as _i1041;
import 'package:iumec/core/services/push_notification_service.dart' as _i1052;
import 'package:iumec/core/utils/member_token_storage.dart' as _i833;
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
import 'package:iumec/data/repositories/course_repository_impl.dart' as _i977;
import 'package:iumec/data/repositories/daily_verse_engagement_repository_impl.dart'
    as _i274;
import 'package:iumec/data/repositories/daily_verse_repository_impl.dart'
    as _i150;
import 'package:iumec/data/repositories/digital_card_repository_impl.dart'
    as _i430;
import 'package:iumec/data/repositories/member_auth_repository_impl.dart'
    as _i242;
import 'package:iumec/data/repositories/member_community_repository_impl.dart'
    as _i884;
import 'package:iumec/data/repositories/member_repository_impl.dart' as _i165;
import 'package:iumec/data/repositories/member_settings_repository_impl.dart'
    as _i1033;
import 'package:iumec/data/repositories/news_repository_impl.dart' as _i348;
import 'package:iumec/data/repositories/offering_repository_impl.dart' as _i64;
import 'package:iumec/data/repositories/pastoral_visit_repository_impl.dart'
    as _i594;
import 'package:iumec/data/repositories/prayer_request_repository_impl.dart'
    as _i912;
import 'package:iumec/data/repositories/push_notification_repository_impl.dart'
    as _i909;
import 'package:iumec/data/repositories/reading_plan_repository_impl.dart'
    as _i20;
import 'package:iumec/data/repositories/sermon_repository_impl.dart' as _i694;
import 'package:iumec/data/repositories/small_group_repository_impl.dart'
    as _i788;
import 'package:iumec/data/repositories/statistics_repository_impl.dart'
    as _i211;
import 'package:iumec/data/repositories/testimony_repository_impl.dart' as _i39;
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
import 'package:iumec/data/sources/remote/course_remote_data_source.dart'
    as _i961;
import 'package:iumec/data/sources/remote/daily_verse_engagement_remote_data_source.dart'
    as _i149;
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart'
    as _i178;
import 'package:iumec/data/sources/remote/digital_card_remote_data_source.dart'
    as _i155;
import 'package:iumec/data/sources/remote/member_auth_remote_data_source.dart'
    as _i834;
import 'package:iumec/data/sources/remote/member_community_remote_data_source.dart'
    as _i158;
import 'package:iumec/data/sources/remote/member_remote_data_source.dart'
    as _i390;
import 'package:iumec/data/sources/remote/member_settings_remote_data_source.dart'
    as _i751;
import 'package:iumec/data/sources/remote/news_remote_data_source.dart'
    as _i424;
import 'package:iumec/data/sources/remote/offering_remote_data_source.dart'
    as _i682;
import 'package:iumec/data/sources/remote/pastoral_visit_remote_data_source.dart'
    as _i547;
import 'package:iumec/data/sources/remote/prayer_request_remote_data_source.dart'
    as _i156;
import 'package:iumec/data/sources/remote/push_notification_remote_data_source.dart'
    as _i259;
import 'package:iumec/data/sources/remote/reading_plan_remote_data_source.dart'
    as _i157;
import 'package:iumec/data/sources/remote/sermon_remote_data_source.dart'
    as _i676;
import 'package:iumec/data/sources/remote/small_group_remote_data_source.dart'
    as _i713;
import 'package:iumec/data/sources/remote/statistics_remote_data_source.dart'
    as _i905;
import 'package:iumec/data/sources/remote/testimony_remote_data_source.dart'
    as _i798;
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
import 'package:iumec/domain/repositories/course_repository.dart' as _i872;
import 'package:iumec/domain/repositories/daily_verse_engagement_repository.dart'
    as _i425;
import 'package:iumec/domain/repositories/daily_verse_repository.dart' as _i563;
import 'package:iumec/domain/repositories/daily_verse_video_cache.dart'
    as _i918;
import 'package:iumec/domain/repositories/digital_card_repository.dart'
    as _i780;
import 'package:iumec/domain/repositories/member_auth_repository.dart' as _i569;
import 'package:iumec/domain/repositories/member_community_repository.dart'
    as _i1048;
import 'package:iumec/domain/repositories/member_repository.dart' as _i210;
import 'package:iumec/domain/repositories/member_settings_repository.dart'
    as _i1058;
import 'package:iumec/domain/repositories/news_repository.dart' as _i1039;
import 'package:iumec/domain/repositories/offering_repository.dart' as _i449;
import 'package:iumec/domain/repositories/pastoral_visit_repository.dart'
    as _i136;
import 'package:iumec/domain/repositories/prayer_request_repository.dart'
    as _i377;
import 'package:iumec/domain/repositories/push_notification_repository.dart'
    as _i258;
import 'package:iumec/domain/repositories/reading_plan_repository.dart'
    as _i795;
import 'package:iumec/domain/repositories/sermon_repository.dart' as _i79;
import 'package:iumec/domain/repositories/small_group_repository.dart' as _i109;
import 'package:iumec/domain/repositories/statistics_repository.dart' as _i1000;
import 'package:iumec/domain/repositories/testimony_repository.dart' as _i501;
import 'package:iumec/domain/repositories/volunteer_repository.dart' as _i1056;
import 'package:iumec/domain/repositories/volunteering_config_repository.dart'
    as _i261;
import 'package:iumec/domain/usecases/add_daily_verse_comment_usecase.dart'
    as _i809;
import 'package:iumec/domain/usecases/add_family_member_usecase.dart' as _i129;
import 'package:iumec/domain/usecases/approve_small_group_member_usecase.dart'
    as _i422;
import 'package:iumec/domain/usecases/auto_check_in_attendance_usecase.dart'
    as _i867;
import 'package:iumec/domain/usecases/cancel_appointment_usecase.dart' as _i280;
import 'package:iumec/domain/usecases/cancel_volunteer_enrollment_usecase.dart'
    as _i15;
import 'package:iumec/domain/usecases/complete_course_lesson_usecase.dart'
    as _i168;
import 'package:iumec/domain/usecases/complete_reading_plan_day_usecase.dart'
    as _i347;
import 'package:iumec/domain/usecases/create_appointment_usecase.dart' as _i484;
import 'package:iumec/domain/usecases/create_attendance_usecase.dart' as _i429;
import 'package:iumec/domain/usecases/create_offering_checkout_usecase.dart'
    as _i1057;
import 'package:iumec/domain/usecases/create_pastoral_visit_usecase.dart'
    as _i928;
import 'package:iumec/domain/usecases/create_prayer_request_usecase.dart'
    as _i962;
import 'package:iumec/domain/usecases/create_testimony_usecase.dart' as _i607;
import 'package:iumec/domain/usecases/create_volunteer_enrollment_usecase.dart'
    as _i375;
import 'package:iumec/domain/usecases/delete_daily_verse_comment_usecase.dart'
    as _i773;
import 'package:iumec/domain/usecases/encourage_testimony_usecase.dart'
    as _i285;
import 'package:iumec/domain/usecases/enroll_course_usecase.dart' as _i816;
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
import 'package:iumec/domain/usecases/get_attendance_summary_usecase.dart'
    as _i364;
import 'package:iumec/domain/usecases/get_attendances_paged_usecase.dart'
    as _i906;
import 'package:iumec/domain/usecases/get_auto_attendance_context_usecase.dart'
    as _i566;
import 'package:iumec/domain/usecases/get_available_slots_usecase.dart'
    as _i528;
import 'package:iumec/domain/usecases/get_cached_daily_verse_video_usecase.dart'
    as _i87;
import 'package:iumec/domain/usecases/get_church_planning_usecase.dart'
    as _i321;
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart' as _i924;
import 'package:iumec/domain/usecases/get_churches_usecase.dart' as _i70;
import 'package:iumec/domain/usecases/get_course_certificate_usecase.dart'
    as _i994;
import 'package:iumec/domain/usecases/get_course_detail_usecase.dart' as _i46;
import 'package:iumec/domain/usecases/get_courses_usecase.dart' as _i577;
import 'package:iumec/domain/usecases/record_course_lesson_video_view_usecase.dart'
    as _i2001;
import 'package:iumec/domain/usecases/get_current_user_usecase.dart' as _i228;
import 'package:iumec/domain/usecases/get_daily_verse_comments_usecase.dart'
    as _i476;
import 'package:iumec/domain/usecases/get_daily_verse_engagement_usecase.dart'
    as _i892;
import 'package:iumec/domain/usecases/get_digital_card_usecase.dart' as _i463;
import 'package:iumec/domain/usecases/get_member_birthdays_usecase.dart'
    as _i967;
import 'package:iumec/domain/usecases/get_member_full_profile_usecase.dart'
    as _i44;
import 'package:iumec/domain/usecases/get_member_statistics_usecase.dart'
    as _i504;
import 'package:iumec/domain/usecases/get_my_course_enrollments_usecase.dart'
    as _i245;
import 'package:iumec/domain/usecases/get_my_daily_verses_usecase.dart'
    as _i227;
import 'package:iumec/domain/usecases/get_news_detail_usecase.dart' as _i238;
import 'package:iumec/domain/usecases/get_news_paged_usecase.dart' as _i502;
import 'package:iumec/domain/usecases/get_offering_categories_usecase.dart'
    as _i618;
import 'package:iumec/domain/usecases/get_pastoral_visits_usecase.dart' as _i74;
import 'package:iumec/domain/usecases/get_pending_events_usecase.dart' as _i333;
import 'package:iumec/domain/usecases/get_pending_services_usecase.dart'
    as _i940;
import 'package:iumec/domain/usecases/get_prayer_requests_usecase.dart'
    as _i573;
import 'package:iumec/domain/usecases/get_reading_plan_detail_usecase.dart'
    as _i973;
import 'package:iumec/domain/usecases/get_reading_plans_usecase.dart' as _i172;
import 'package:iumec/domain/usecases/get_sermon_detail_usecase.dart' as _i923;
import 'package:iumec/domain/usecases/get_sermon_series_usecase.dart' as _i910;
import 'package:iumec/domain/usecases/get_sermons_usecase.dart' as _i319;
import 'package:iumec/domain/usecases/get_small_group_detail_usecase.dart'
    as _i591;
import 'package:iumec/domain/usecases/get_small_groups_usecase.dart' as _i568;
import 'package:iumec/domain/usecases/get_spiritual_profile_usecase.dart'
    as _i819;
import 'package:iumec/domain/usecases/get_system_statistics_usecase.dart'
    as _i1019;
import 'package:iumec/domain/usecases/get_testimonies_usecase.dart' as _i653;
import 'package:iumec/domain/usecases/get_today_daily_verse_usecase.dart'
    as _i964;
import 'package:iumec/domain/usecases/get_volunteer_enrollments_paged_usecase.dart'
    as _i19;
import 'package:iumec/domain/usecases/get_volunteer_opportunities_paged_usecase.dart'
    as _i628;
import 'package:iumec/domain/usecases/get_volunteer_opportunity_detail_usecase.dart'
    as _i859;
import 'package:iumec/domain/usecases/get_volunteering_config_usecase.dart'
    as _i84;
import 'package:iumec/domain/usecases/join_small_group_usecase.dart' as _i858;
import 'package:iumec/domain/usecases/leave_small_group_usecase.dart' as _i728;
import 'package:iumec/domain/usecases/login_usecase.dart' as _i303;
import 'package:iumec/domain/usecases/logout_usecase.dart' as _i1055;
import 'package:iumec/domain/usecases/mark_prayer_answered_usecase.dart'
    as _i170;
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart'
    as _i721;
import 'package:iumec/domain/usecases/record_small_group_session_usecase.dart'
    as _i80;
import 'package:iumec/domain/usecases/register_device_token_usecase.dart'
    as _i590;
import 'package:iumec/domain/usecases/register_member_usecase.dart' as _i726;
import 'package:iumec/domain/usecases/remove_family_member_usecase.dart'
    as _i944;
import 'package:iumec/domain/usecases/request_donation_certificate_usecase.dart'
    as _i966;
import 'package:iumec/domain/usecases/reschedule_appointment_usecase.dart'
    as _i29;
import 'package:iumec/domain/usecases/save_language_code_usecase.dart' as _i3;
import 'package:iumec/domain/usecases/save_theme_mode_usecase.dart' as _i963;
import 'package:iumec/domain/usecases/set_daily_verse_reaction_usecase.dart'
    as _i284;
import 'package:iumec/domain/usecases/start_reading_plan_usecase.dart' as _i548;
import 'package:iumec/domain/usecases/toggle_pray_usecase.dart' as _i935;
import 'package:iumec/domain/usecases/unregister_device_token_usecase.dart'
    as _i411;
import 'package:iumec/domain/usecases/update_member_preferences_usecase.dart'
    as _i1068;
import 'package:iumec/domain/usecases/update_member_profile_usecase.dart'
    as _i345;
import 'package:iumec/domain/usecases/verify_2fa_usecase.dart' as _i316;
import 'package:iumec/presentation/providers/app_config_provider.dart' as _i159;
import 'package:iumec/presentation/providers/app_settings_provider.dart'
    as _i339;
import 'package:iumec/presentation/providers/appointment_detail_provider.dart'
    as _i603;
import 'package:iumec/presentation/providers/attendance_detail_provider.dart'
    as _i2;
import 'package:iumec/presentation/providers/auth_provider.dart' as _i643;
import 'package:iumec/presentation/providers/auto_attendance_provider.dart'
    as _i1023;
import 'package:iumec/presentation/providers/church_planning_provider.dart'
    as _i482;
import 'package:iumec/presentation/providers/church_selector_provider.dart'
    as _i786;
import 'package:iumec/presentation/providers/churches_provider.dart' as _i911;
import 'package:iumec/presentation/providers/courses_provider.dart' as _i766;
import 'package:iumec/presentation/providers/daily_verse_comments_provider.dart'
    as _i666;
import 'package:iumec/presentation/providers/daily_verse_engagement_provider.dart'
    as _i7;
import 'package:iumec/presentation/providers/daily_verse_provider.dart'
    as _i477;
import 'package:iumec/presentation/providers/digital_card_provider.dart'
    as _i665;
import 'package:iumec/presentation/providers/events_provider.dart' as _i540;
import 'package:iumec/presentation/providers/member_community_provider.dart'
    as _i353;
import 'package:iumec/presentation/providers/member_session_provider.dart'
    as _i23;
import 'package:iumec/presentation/providers/member_settings_provider.dart'
    as _i162;
import 'package:iumec/presentation/providers/my_appointments_provider.dart'
    as _i97;
import 'package:iumec/presentation/providers/my_attendances_provider.dart'
    as _i362;
import 'package:iumec/presentation/providers/my_daily_verses_provider.dart'
    as _i875;
import 'package:iumec/presentation/providers/my_event_registrations_provider.dart'
    as _i465;
import 'package:iumec/presentation/providers/my_volunteer_enrollments_provider.dart'
    as _i207;
import 'package:iumec/presentation/providers/new_appointment_provider.dart'
    as _i11;
import 'package:iumec/presentation/providers/news_detail_provider.dart' as _i45;
import 'package:iumec/presentation/providers/news_provider.dart' as _i213;
import 'package:iumec/presentation/providers/offerings_provider.dart' as _i114;
import 'package:iumec/presentation/providers/pastoral_visits_provider.dart'
    as _i330;
import 'package:iumec/presentation/providers/pending_attendance_provider.dart'
    as _i580;
import 'package:iumec/presentation/providers/prayer_requests_provider.dart'
    as _i868;
import 'package:iumec/presentation/providers/reading_plans_provider.dart'
    as _i192;
import 'package:iumec/presentation/providers/registration_provider.dart'
    as _i604;
import 'package:iumec/presentation/providers/sermons_provider.dart' as _i937;
import 'package:iumec/presentation/providers/small_groups_provider.dart'
    as _i376;
import 'package:iumec/presentation/providers/statistics_provider.dart'
    as _i1030;
import 'package:iumec/presentation/providers/testimonies_provider.dart'
    as _i617;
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
    gh.lazySingleton<_i248.InAppUpdateService>(
      () => _i248.InAppUpdateService(),
    );
    gh.lazySingleton<_i833.MemberTokenStorage>(
      () => _i833.MemberTokenStorage(),
    );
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
    gh.lazySingleton<_i341.AppSettingsRepository>(
      () => _i334.AppSettingsRepositoryImpl(
        gh<_i727.AppSettingsLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i519.Client>(
      () => registerModule.httpClient(gh<_i833.MemberTokenStorage>()),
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
    gh.lazySingleton<_i339.AppSettingsProvider>(
      () => _i339.AppSettingsProvider(
        gh<_i199.GetAppSettingsUseCase>(),
        gh<_i963.SaveThemeModeUseCase>(),
        gh<_i3.SaveLanguageCodeUseCase>(),
      ),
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
    gh.lazySingleton<_i961.CourseRemoteDataSource>(
      () => _i961.CourseRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i149.DailyVerseEngagementRemoteDataSource>(
      () => _i149.DailyVerseEngagementRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i178.DailyVerseRemoteDataSource>(
      () => _i178.DailyVerseRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i155.DigitalCardRemoteDataSource>(
      () => _i155.DigitalCardRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i834.MemberAuthRemoteDataSource>(
      () => _i834.MemberAuthRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i158.MemberCommunityRemoteDataSource>(
      () => _i158.MemberCommunityRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i390.MemberRemoteDataSource>(
      () => _i390.MemberRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i751.MemberSettingsRemoteDataSource>(
      () => _i751.MemberSettingsRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i424.NewsRemoteDataSource>(
      () => _i424.NewsRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i682.OfferingRemoteDataSource>(
      () => _i682.OfferingRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i547.PastoralVisitRemoteDataSource>(
      () => _i547.PastoralVisitRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i156.PrayerRequestRemoteDataSource>(
      () => _i156.PrayerRequestRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i259.PushNotificationRemoteDataSource>(
      () => _i259.PushNotificationRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i157.ReadingPlanRemoteDataSource>(
      () => _i157.ReadingPlanRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i3001.DailyChallengeRemoteDataSource>(
      () => _i3001.DailyChallengeRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i676.SermonRemoteDataSource>(
      () => _i676.SermonRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i713.SmallGroupRemoteDataSource>(
      () => _i713.SmallGroupRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i905.StatisticsRemoteDataSource>(
      () => _i905.StatisticsRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i798.TestimonyRemoteDataSource>(
      () => _i798.TestimonyRemoteDataSource(gh<_i519.Client>()),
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
    gh.lazySingleton<_i449.OfferingRepository>(
      () => _i64.OfferingRepositoryImpl(gh<_i682.OfferingRemoteDataSource>()),
    );
    gh.lazySingleton<_i377.PrayerRequestRepository>(
      () => _i912.PrayerRequestRepositoryImpl(
        gh<_i156.PrayerRequestRemoteDataSource>(),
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
    gh.lazySingleton<_i780.DigitalCardRepository>(
      () => _i430.DigitalCardRepositoryImpl(
        gh<_i155.DigitalCardRemoteDataSource>(),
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
    gh.lazySingleton<_i1057.CreateOfferingCheckoutUseCase>(
      () =>
          _i1057.CreateOfferingCheckoutUseCase(gh<_i449.OfferingRepository>()),
    );
    gh.lazySingleton<_i618.GetOfferingCategoriesUseCase>(
      () => _i618.GetOfferingCategoriesUseCase(gh<_i449.OfferingRepository>()),
    );
    gh.lazySingleton<_i966.RequestDonationCertificateUseCase>(
      () => _i966.RequestDonationCertificateUseCase(
        gh<_i449.OfferingRepository>(),
      ),
    );
    gh.lazySingleton<_i114.OfferingsProvider>(
      () => _i114.OfferingsProvider(
        gh<_i618.GetOfferingCategoriesUseCase>(),
        gh<_i1057.CreateOfferingCheckoutUseCase>(),
        gh<_i966.RequestDonationCertificateUseCase>(),
      ),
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
      () => _i150.DailyVerseRepositoryImpl(
        gh<_i178.DailyVerseRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i136.PastoralVisitRepository>(
      () => _i594.PastoralVisitRepositoryImpl(
        gh<_i547.PastoralVisitRemoteDataSource>(),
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
    gh.lazySingleton<_i1048.MemberCommunityRepository>(
      () => _i884.MemberCommunityRepositoryImpl(
        gh<_i158.MemberCommunityRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i928.CreatePastoralVisitUseCase>(
      () =>
          _i928.CreatePastoralVisitUseCase(gh<_i136.PastoralVisitRepository>()),
    );
    gh.lazySingleton<_i74.GetPastoralVisitsUseCase>(
      () => _i74.GetPastoralVisitsUseCase(gh<_i136.PastoralVisitRepository>()),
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
    gh.lazySingleton<_i425.DailyVerseEngagementRepository>(
      () => _i274.DailyVerseEngagementRepositoryImpl(
        gh<_i149.DailyVerseEngagementRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i258.PushNotificationRepository>(
      () => _i909.PushNotificationRepositoryImpl(
        gh<_i259.PushNotificationRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i79.SermonRepository>(
      () => _i694.SermonRepositoryImpl(gh<_i676.SermonRemoteDataSource>()),
    );
    gh.lazySingleton<_i795.ReadingPlanRepository>(
      () => _i20.ReadingPlanRepositoryImpl(
        gh<_i157.ReadingPlanRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i3002.DailyChallengeRepository>(
      () => _i3003.DailyChallengeRepositoryImpl(
        gh<_i3001.DailyChallengeRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i962.CreatePrayerRequestUseCase>(
      () =>
          _i962.CreatePrayerRequestUseCase(gh<_i377.PrayerRequestRepository>()),
    );
    gh.lazySingleton<_i573.GetPrayerRequestsUseCase>(
      () => _i573.GetPrayerRequestsUseCase(gh<_i377.PrayerRequestRepository>()),
    );
    gh.lazySingleton<_i170.MarkPrayerAnsweredUseCase>(
      () =>
          _i170.MarkPrayerAnsweredUseCase(gh<_i377.PrayerRequestRepository>()),
    );
    gh.lazySingleton<_i935.TogglePrayUseCase>(
      () => _i935.TogglePrayUseCase(gh<_i377.PrayerRequestRepository>()),
    );
    gh.factory<_i1030.StatisticsProvider>(
      () => _i1030.StatisticsProvider(
        gh<_i1019.GetSystemStatisticsUseCase>(),
        gh<_i587.GetAreaChartsUseCase>(),
      ),
    );
    gh.lazySingleton<_i1058.MemberSettingsRepository>(
      () => _i1033.MemberSettingsRepositoryImpl(
        gh<_i751.MemberSettingsRemoteDataSource>(),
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
    gh.lazySingleton<_i109.SmallGroupRepository>(
      () => _i788.SmallGroupRepositoryImpl(
        gh<_i713.SmallGroupRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i501.TestimonyRepository>(
      () => _i39.TestimonyRepositoryImpl(gh<_i798.TestimonyRemoteDataSource>()),
    );
    gh.lazySingleton<_i463.GetDigitalCardUseCase>(
      () => _i463.GetDigitalCardUseCase(gh<_i780.DigitalCardRepository>()),
    );
    gh.lazySingleton<_i872.CourseRepository>(
      () => _i977.CourseRepositoryImpl(gh<_i961.CourseRemoteDataSource>()),
    );
    gh.lazySingleton<_i867.AutoCheckInAttendanceUseCase>(
      () =>
          _i867.AutoCheckInAttendanceUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i429.CreateAttendanceUseCase>(
      () => _i429.CreateAttendanceUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i933.GetAttendanceDetailUseCase>(
      () => _i933.GetAttendanceDetailUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i364.GetAttendanceSummaryUseCase>(
      () => _i364.GetAttendanceSummaryUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i906.GetAttendancesPagedUseCase>(
      () => _i906.GetAttendancesPagedUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i566.GetAutoAttendanceContextUseCase>(
      () => _i566.GetAutoAttendanceContextUseCase(
        gh<_i614.AttendanceRepository>(),
      ),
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
    gh.factory<_i540.EventsProvider>(
      () => _i540.EventsProvider(gh<_i179.EventApiService>()),
    );
    gh.factory<_i465.MyEventRegistrationsProvider>(
      () => _i465.MyEventRegistrationsProvider(gh<_i179.EventApiService>()),
    );
    gh.lazySingleton<_i569.MemberAuthRepository>(
      () => _i242.MemberAuthRepositoryImpl(
        gh<_i834.MemberAuthRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i809.AddDailyVerseCommentUseCase>(
      () => _i809.AddDailyVerseCommentUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i773.DeleteDailyVerseCommentUseCase>(
      () => _i773.DeleteDailyVerseCommentUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i476.GetDailyVerseCommentsUseCase>(
      () => _i476.GetDailyVerseCommentsUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i892.GetDailyVerseEngagementUseCase>(
      () => _i892.GetDailyVerseEngagementUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i227.GetMyDailyVersesUseCase>(
      () => _i227.GetMyDailyVersesUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i284.SetDailyVerseReactionUseCase>(
      () => _i284.SetDailyVerseReactionUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.factory<_i875.MyDailyVersesProvider>(
      () => _i875.MyDailyVersesProvider(gh<_i227.GetMyDailyVersesUseCase>()),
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
    gh.lazySingleton<_i29.RescheduleAppointmentUseCase>(
      () =>
          _i29.RescheduleAppointmentUseCase(gh<_i837.AppointmentRepository>()),
    );
    gh.lazySingleton<_i129.AddFamilyMemberUseCase>(
      () => _i129.AddFamilyMemberUseCase(gh<_i1058.MemberSettingsRepository>()),
    );
    gh.lazySingleton<_i44.GetMemberFullProfileUseCase>(
      () => _i44.GetMemberFullProfileUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i944.RemoveFamilyMemberUseCase>(
      () => _i944.RemoveFamilyMemberUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i1068.UpdateMemberPreferencesUseCase>(
      () => _i1068.UpdateMemberPreferencesUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i345.UpdateMemberProfileUseCase>(
      () => _i345.UpdateMemberProfileUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i362.MyAttendancesProvider>(
      () => _i362.MyAttendancesProvider(
        gh<_i906.GetAttendancesPagedUseCase>(),
        gh<_i364.GetAttendanceSummaryUseCase>(),
      ),
    );
    gh.factory<_i603.AppointmentDetailProvider>(
      () => _i603.AppointmentDetailProvider(
        gh<_i572.GetAppointmentDetailUseCase>(),
        gh<_i280.CancelAppointmentUseCase>(),
        gh<_i29.RescheduleAppointmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i330.PastoralVisitsProvider>(
      () => _i330.PastoralVisitsProvider(
        gh<_i74.GetPastoralVisitsUseCase>(),
        gh<_i928.CreatePastoralVisitUseCase>(),
      ),
    );
    gh.lazySingleton<_i162.MemberSettingsProvider>(
      () => _i162.MemberSettingsProvider(
        gh<_i44.GetMemberFullProfileUseCase>(),
        gh<_i345.UpdateMemberProfileUseCase>(),
        gh<_i1068.UpdateMemberPreferencesUseCase>(),
        gh<_i129.AddFamilyMemberUseCase>(),
        gh<_i944.RemoveFamilyMemberUseCase>(),
      ),
    );
    gh.lazySingleton<_i1001.VolunteerOpportunitiesProvider>(
      () => _i1001.VolunteerOpportunitiesProvider(
        gh<_i628.GetVolunteerOpportunitiesPagedUseCase>(),
      ),
    );
    gh.lazySingleton<_i868.PrayerRequestsProvider>(
      () => _i868.PrayerRequestsProvider(
        gh<_i573.GetPrayerRequestsUseCase>(),
        gh<_i962.CreatePrayerRequestUseCase>(),
        gh<_i935.TogglePrayUseCase>(),
        gh<_i170.MarkPrayerAnsweredUseCase>(),
      ),
    );
    gh.factory<_i604.RegistrationProvider>(
      () => _i604.RegistrationProvider(gh<_i726.RegisterMemberUseCase>()),
    );
    gh.lazySingleton<_i228.GetCurrentUserUseCase>(
      () => _i228.GetCurrentUserUseCase(gh<_i8.AuthRepository>()),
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
    gh.factory<_i45.NewsDetailProvider>(
      () => _i45.NewsDetailProvider(gh<_i238.GetNewsDetailUseCase>()),
    );
    gh.factory<_i7.DailyVerseEngagementProvider>(
      () => _i7.DailyVerseEngagementProvider(
        gh<_i284.SetDailyVerseReactionUseCase>(),
        gh<_i892.GetDailyVerseEngagementUseCase>(),
      ),
    );
    gh.lazySingleton<_i923.GetSermonDetailUseCase>(
      () => _i923.GetSermonDetailUseCase(gh<_i79.SermonRepository>()),
    );
    gh.lazySingleton<_i910.GetSermonSeriesUseCase>(
      () => _i910.GetSermonSeriesUseCase(gh<_i79.SermonRepository>()),
    );
    gh.lazySingleton<_i319.GetSermonsUseCase>(
      () => _i319.GetSermonsUseCase(gh<_i79.SermonRepository>()),
    );
    gh.lazySingleton<_i916.VolunteeringConfigProvider>(
      () => _i916.VolunteeringConfigProvider(
        gh<_i84.GetVolunteeringConfigUseCase>(),
      ),
    );
    gh.lazySingleton<_i937.SermonsProvider>(
      () => _i937.SermonsProvider(
        gh<_i910.GetSermonSeriesUseCase>(),
        gh<_i319.GetSermonsUseCase>(),
        gh<_i923.GetSermonDetailUseCase>(),
      ),
    );
    gh.lazySingleton<_i347.CompleteReadingPlanDayUseCase>(
      () => _i347.CompleteReadingPlanDayUseCase(
        gh<_i795.ReadingPlanRepository>(),
      ),
    );
    gh.lazySingleton<_i973.GetReadingPlanDetailUseCase>(
      () =>
          _i973.GetReadingPlanDetailUseCase(gh<_i795.ReadingPlanRepository>()),
    );
    gh.lazySingleton<_i172.GetReadingPlansUseCase>(
      () => _i172.GetReadingPlansUseCase(gh<_i795.ReadingPlanRepository>()),
    );
    gh.lazySingleton<_i548.StartReadingPlanUseCase>(
      () => _i548.StartReadingPlanUseCase(gh<_i795.ReadingPlanRepository>()),
    );
    gh.lazySingleton<_i3004.GetDailyChallengeTodayUseCase>(
      () => _i3004.GetDailyChallengeTodayUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i3005.GetDailyChallengeStatsUseCase>(
      () => _i3005.GetDailyChallengeStatsUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i3006.SubmitDailyChallengeAnswerUseCase>(
      () => _i3006.SubmitDailyChallengeAnswerUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i3007.GetDailyChallengeRankingUseCase>(
      () => _i3007.GetDailyChallengeRankingUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i3008.GetDailyChallengeHistoryUseCase>(
      () => _i3008.GetDailyChallengeHistoryUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i3009.GetDailyChallengeQuestionUseCase>(
      () => _i3009.GetDailyChallengeQuestionUseCase(gh<_i3002.DailyChallengeRepository>()),
    );
    gh.lazySingleton<_i665.DigitalCardProvider>(
      () => _i665.DigitalCardProvider(gh<_i463.GetDigitalCardUseCase>()),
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
    gh.lazySingleton<_i964.GetTodayDailyVerseUseCase>(
      () => _i964.GetTodayDailyVerseUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.lazySingleton<_i721.RecordDailyVerseViewUseCase>(
      () => _i721.RecordDailyVerseViewUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.lazySingleton<_i967.GetMemberBirthdaysUseCase>(
      () => _i967.GetMemberBirthdaysUseCase(
        gh<_i1048.MemberCommunityRepository>(),
      ),
    );
    gh.lazySingleton<_i819.GetSpiritualProfileUseCase>(
      () => _i819.GetSpiritualProfileUseCase(
        gh<_i1048.MemberCommunityRepository>(),
      ),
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
    gh.lazySingleton<_i1023.AutoAttendanceProvider>(
      () => _i1023.AutoAttendanceProvider(
        gh<_i566.GetAutoAttendanceContextUseCase>(),
        gh<_i867.AutoCheckInAttendanceUseCase>(),
        gh<_i362.MyAttendancesProvider>(),
        gh<_i1052.PushNotificationService>(),
        gh<_i519.Client>(),
      ),
    );
    gh.lazySingleton<_i213.NewsProvider>(
      () => _i213.NewsProvider(gh<_i502.GetNewsPagedUseCase>()),
    );
    gh.lazySingleton<_i168.CompleteCourseLessonUseCase>(
      () => _i168.CompleteCourseLessonUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i816.EnrollCourseUseCase>(
      () => _i816.EnrollCourseUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i994.GetCourseCertificateUseCase>(
      () => _i994.GetCourseCertificateUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i46.GetCourseDetailUseCase>(
      () => _i46.GetCourseDetailUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i577.GetCoursesUseCase>(
      () => _i577.GetCoursesUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i245.GetMyCourseEnrollmentsUseCase>(
      () => _i245.GetMyCourseEnrollmentsUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i2001.RecordCourseLessonVideoViewUseCase>(
      () => _i2001.RecordCourseLessonVideoViewUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i192.ReadingPlansProvider>(
      () => _i192.ReadingPlansProvider(
        gh<_i172.GetReadingPlansUseCase>(),
        gh<_i973.GetReadingPlanDetailUseCase>(),
        gh<_i548.StartReadingPlanUseCase>(),
        gh<_i347.CompleteReadingPlanDayUseCase>(),
      ),
    );
    gh.lazySingleton<_i3010.DailyChallengeProvider>(
      () => _i3010.DailyChallengeProvider(
        gh<_i3004.GetDailyChallengeTodayUseCase>(),
        gh<_i3005.GetDailyChallengeStatsUseCase>(),
        gh<_i3006.SubmitDailyChallengeAnswerUseCase>(),
      ),
    );
    gh.lazySingleton<_i3011.DailyChallengeExtrasProvider>(
      () => _i3011.DailyChallengeExtrasProvider(
        gh<_i3007.GetDailyChallengeRankingUseCase>(),
        gh<_i3008.GetDailyChallengeHistoryUseCase>(),
        gh<_i3009.GetDailyChallengeQuestionUseCase>(),
      ),
    );
    gh.factory<_i666.DailyVerseCommentsProvider>(
      () => _i666.DailyVerseCommentsProvider(
        gh<_i476.GetDailyVerseCommentsUseCase>(),
        gh<_i809.AddDailyVerseCommentUseCase>(),
        gh<_i773.DeleteDailyVerseCommentUseCase>(),
      ),
    );
    gh.lazySingleton<_i97.MyAppointmentsProvider>(
      () =>
          _i97.MyAppointmentsProvider(gh<_i615.GetAppointmentsPagedUseCase>()),
    );
    gh.lazySingleton<_i607.CreateTestimonyUseCase>(
      () => _i607.CreateTestimonyUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i285.EncourageTestimonyUseCase>(
      () => _i285.EncourageTestimonyUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i653.GetTestimoniesUseCase>(
      () => _i653.GetTestimoniesUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i643.AuthProvider>(
      () => _i643.AuthProvider(
        gh<_i303.LoginUseCase>(),
        gh<_i228.GetCurrentUserUseCase>(),
        gh<_i1055.LogoutUseCase>(),
        gh<_i316.Verify2FaUseCase>(),
      ),
    );
    gh.lazySingleton<_i477.DailyVerseProvider>(
      () => _i477.DailyVerseProvider(
        gh<_i964.GetTodayDailyVerseUseCase>(),
        gh<_i721.RecordDailyVerseViewUseCase>(),
        gh<_i87.GetCachedDailyVerseVideoUseCase>(),
        gh<_i563.DailyVerseRepository>(),
      ),
    );
    gh.lazySingleton<_i422.ApproveSmallGroupMemberUseCase>(
      () => _i422.ApproveSmallGroupMemberUseCase(
        gh<_i109.SmallGroupRepository>(),
      ),
    );
    gh.lazySingleton<_i591.GetSmallGroupDetailUseCase>(
      () => _i591.GetSmallGroupDetailUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i568.GetSmallGroupsUseCase>(
      () => _i568.GetSmallGroupsUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i858.JoinSmallGroupUseCase>(
      () => _i858.JoinSmallGroupUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i728.LeaveSmallGroupUseCase>(
      () => _i728.LeaveSmallGroupUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i80.RecordSmallGroupSessionUseCase>(
      () =>
          _i80.RecordSmallGroupSessionUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i1041.NotificationNavigationService>(
      () => _i1041.NotificationNavigationService(
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.lazySingleton<_i3012.DailyContentRefreshService>(
      () => _i3012.DailyContentRefreshService(
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.lazySingleton<_i766.CoursesProvider>(
      () => _i766.CoursesProvider(
        gh<_i577.GetCoursesUseCase>(),
        gh<_i46.GetCourseDetailUseCase>(),
        gh<_i816.EnrollCourseUseCase>(),
        gh<_i245.GetMyCourseEnrollmentsUseCase>(),
        gh<_i168.CompleteCourseLessonUseCase>(),
        gh<_i994.GetCourseCertificateUseCase>(),
        gh<_i2001.RecordCourseLessonVideoViewUseCase>(),
      ),
    );
    gh.lazySingleton<_i911.ChurchesProvider>(
      () => _i911.ChurchesProvider(gh<_i70.GetChurchesUseCase>()),
    );
    gh.lazySingleton<_i353.MemberCommunityProvider>(
      () => _i353.MemberCommunityProvider(
        gh<_i819.GetSpiritualProfileUseCase>(),
        gh<_i967.GetMemberBirthdaysUseCase>(),
      ),
    );
    gh.lazySingleton<_i617.TestimoniesProvider>(
      () => _i617.TestimoniesProvider(
        gh<_i653.GetTestimoniesUseCase>(),
        gh<_i607.CreateTestimonyUseCase>(),
        gh<_i285.EncourageTestimonyUseCase>(),
      ),
    );
    gh.factory<_i482.ChurchPlanningProvider>(
      () => _i482.ChurchPlanningProvider(gh<_i321.GetChurchPlanningUseCase>()),
    );
    gh.lazySingleton<_i23.MemberSessionProvider>(
      () => _i23.MemberSessionProvider(
        gh<_i569.MemberAuthRepository>(),
        gh<_i833.MemberTokenStorage>(),
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.factory<_i786.ChurchSelectorProvider>(
      () => _i786.ChurchSelectorProvider(gh<_i924.GetChurchesPagedUseCase>()),
    );
    gh.lazySingleton<_i376.SmallGroupsProvider>(
      () => _i376.SmallGroupsProvider(
        gh<_i568.GetSmallGroupsUseCase>(),
        gh<_i591.GetSmallGroupDetailUseCase>(),
        gh<_i858.JoinSmallGroupUseCase>(),
        gh<_i728.LeaveSmallGroupUseCase>(),
        gh<_i422.ApproveSmallGroupMemberUseCase>(),
        gh<_i80.RecordSmallGroupSessionUseCase>(),
      ),
    );
    gh.lazySingleton<_i4001.CourseAssessmentRemoteDataSource>(
      () => _i4001.CourseAssessmentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i4002.LessonCommentRemoteDataSource>(
      () => _i4002.LessonCommentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i4003.CourseAssessmentRepository>(
      () => _i4004.CourseAssessmentRepositoryImpl(
        gh<_i4001.CourseAssessmentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i4005.LessonCommentRepository>(
      () => _i4006.LessonCommentRepositoryImpl(
        gh<_i4002.LessonCommentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i4007.StartAssessmentAttemptUseCase>(
      () => _i4007.StartAssessmentAttemptUseCase(gh<_i4003.CourseAssessmentRepository>()),
    );
    gh.lazySingleton<_i4008.SubmitAssessmentAttemptUseCase>(
      () => _i4008.SubmitAssessmentAttemptUseCase(gh<_i4003.CourseAssessmentRepository>()),
    );
    gh.lazySingleton<_i4009.GetAssessmentResultUseCase>(
      () => _i4009.GetAssessmentResultUseCase(gh<_i4003.CourseAssessmentRepository>()),
    );
    gh.lazySingleton<_i4010.GetLessonCommentsUseCase>(
      () => _i4010.GetLessonCommentsUseCase(gh<_i4005.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i4011.PostLessonCommentUseCase>(
      () => _i4011.PostLessonCommentUseCase(gh<_i4005.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i4012.UpdateLessonCommentUseCase>(
      () => _i4012.UpdateLessonCommentUseCase(gh<_i4005.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i4013.DeleteLessonCommentUseCase>(
      () => _i4013.DeleteLessonCommentUseCase(gh<_i4005.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i4014.ResolveLessonCommentUseCase>(
      () => _i4014.ResolveLessonCommentUseCase(gh<_i4005.LessonCommentRepository>()),
    );
    gh.factory<_i4015.AssessmentAttemptProvider>(
      () => _i4015.AssessmentAttemptProvider(
        gh<_i4007.StartAssessmentAttemptUseCase>(),
        gh<_i4008.SubmitAssessmentAttemptUseCase>(),
        gh<_i4009.GetAssessmentResultUseCase>(),
      ),
    );
    gh.factory<_i4016.LessonDiscussionProvider>(
      () => _i4016.LessonDiscussionProvider(
        gh<_i4010.GetLessonCommentsUseCase>(),
        gh<_i4011.PostLessonCommentUseCase>(),
        gh<_i4012.UpdateLessonCommentUseCase>(),
        gh<_i4013.DeleteLessonCommentUseCase>(),
        gh<_i4014.ResolveLessonCommentUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i152.RegisterModule {}

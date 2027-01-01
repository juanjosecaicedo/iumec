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
import 'package:iumec/core/di/register_module.dart' as _i153;
import 'package:iumec/core/metronome/metronome_engine.dart' as _i814;
import 'package:iumec/core/services/daily_content_refresh_service.dart'
    as _i116;
import 'package:iumec/core/services/device_location_service.dart' as _i411;
import 'package:iumec/core/services/in_app_update_service.dart' as _i248;
import 'package:iumec/core/services/notification_navigation_service.dart'
    as _i1041;
import 'package:iumec/core/services/push_notification_service.dart' as _i1052;
import 'package:iumec/core/utils/member_token_storage.dart' as _i833;
import 'package:iumec/core/utils/token_storage.dart' as _i1051;
import 'package:iumec/data/repositories/app_config_repository_impl.dart'
    as _i488;
import 'package:iumec/data/repositories/app_settings_repository_impl.dart'
    as _i334;
import 'package:iumec/data/repositories/appointment_repository_impl.dart'
    as _i799;
import 'package:iumec/data/repositories/attendance_repository_impl.dart'
    as _i845;
import 'package:iumec/data/repositories/auth_repository_impl.dart' as _i244;
import 'package:iumec/data/repositories/chat_extras_repository_impl.dart'
    as _i76;
import 'package:iumec/data/repositories/chat_polls_repository_impl.dart'
    as _i245;
import 'package:iumec/data/repositories/chat_realtime_repository_impl.dart'
    as _i860;
import 'package:iumec/data/repositories/church_repository_impl.dart' as _i18;
import 'package:iumec/data/repositories/course_assessment_repository_impl.dart'
    as _i192;
import 'package:iumec/data/repositories/course_repository_impl.dart' as _i977;
import 'package:iumec/data/repositories/daily_challenge_competition_repository_impl.dart'
    as _i839;
import 'package:iumec/data/repositories/daily_challenge_repository_impl.dart'
    as _i159;
import 'package:iumec/data/repositories/daily_verse_engagement_repository_impl.dart'
    as _i274;
import 'package:iumec/data/repositories/daily_verse_live_repository_impl.dart'
    as _i164;
import 'package:iumec/data/repositories/daily_verse_repository_impl.dart'
    as _i152;
import 'package:iumec/data/repositories/digital_card_repository_impl.dart'
    as _i430;
import 'package:iumec/data/repositories/emoji_repository_impl.dart' as _i251;
import 'package:iumec/data/repositories/event_store_repository_impl.dart'
    as _i746;
import 'package:iumec/data/repositories/friend_challenge_repository_impl.dart'
    as _i635;
import 'package:iumec/data/repositories/game_sound_repository_impl.dart'
    as _i1018;
import 'package:iumec/data/repositories/kids_checkin_repository_impl.dart'
    as _i306;
import 'package:iumec/data/repositories/lesson_comment_repository_impl.dart'
    as _i318;
import 'package:iumec/data/repositories/member_auth_repository_impl.dart'
    as _i242;
import 'package:iumec/data/repositories/member_avatar_repository_impl.dart'
    as _i571;
import 'package:iumec/data/repositories/member_chat_repository_impl.dart'
    as _i792;
import 'package:iumec/data/repositories/member_community_repository_impl.dart'
    as _i884;
import 'package:iumec/data/repositories/member_repository_impl.dart' as _i165;
import 'package:iumec/data/repositories/member_settings_repository_impl.dart'
    as _i1033;
import 'package:iumec/data/repositories/metronome_repository_impl.dart'
    as _i594;
import 'package:iumec/data/repositories/news_engagement_repository_impl.dart'
    as _i851;
import 'package:iumec/data/repositories/news_live_repository_impl.dart'
    as _i770;
import 'package:iumec/data/repositories/news_repository_impl.dart' as _i348;
import 'package:iumec/data/repositories/offering_repository_impl.dart' as _i64;
import 'package:iumec/data/repositories/pastoral_visit_repository_impl.dart'
    as _i595;
import 'package:iumec/data/repositories/prayer_request_repository_impl.dart'
    as _i912;
import 'package:iumec/data/repositories/prayer_wall_repository_impl.dart'
    as _i784;
import 'package:iumec/data/repositories/push_notification_repository_impl.dart'
    as _i909;
import 'package:iumec/data/repositories/reading_plan_repository_impl.dart'
    as _i20;
import 'package:iumec/data/repositories/sermon_repository_impl.dart' as _i694;
import 'package:iumec/data/repositories/small_group_repository_impl.dart'
    as _i788;
import 'package:iumec/data/repositories/statistics_repository_impl.dart'
    as _i211;
import 'package:iumec/data/repositories/team_channel_repository_impl.dart'
    as _i967;
import 'package:iumec/data/repositories/testimony_repository_impl.dart' as _i39;
import 'package:iumec/data/repositories/volunteer_repository_impl.dart'
    as _i355;
import 'package:iumec/data/repositories/volunteering_config_repository_impl.dart'
    as _i219;
import 'package:iumec/data/repositories/word_search_repository_impl.dart'
    as _i1061;
import 'package:iumec/data/repositories/worship_access_repository_impl.dart'
    as _i781;
import 'package:iumec/data/repositories/worship_agenda_repository_impl.dart'
    as _i112;
import 'package:iumec/data/repositories/worship_chat_repository_impl.dart'
    as _i919;
import 'package:iumec/data/repositories/worship_organize_repository_impl.dart'
    as _i532;
import 'package:iumec/data/repositories/worship_plan_repository_impl.dart'
    as _i558;
import 'package:iumec/data/repositories/worship_songs_repository_impl.dart'
    as _i263;
import 'package:iumec/data/repositories/worship_templates_repository_impl.dart'
    as _i730;
import 'package:iumec/data/sources/local/app_config_local_data_source.dart'
    as _i43;
import 'package:iumec/data/sources/local/app_settings_local_data_source.dart'
    as _i727;
import 'package:iumec/data/sources/local/daily_verse_today_cache.dart' as _i280;
import 'package:iumec/data/sources/local/daily_verse_video_cache_impl.dart'
    as _i26;
import 'package:iumec/data/sources/local/emoji_local_data_source.dart' as _i996;
import 'package:iumec/data/sources/local/game_sound_local_data_source.dart'
    as _i717;
import 'package:iumec/data/sources/local/member_avatar_cache_impl.dart'
    as _i331;
import 'package:iumec/data/sources/local/metronome_local_data_source.dart'
    as _i446;
import 'package:iumec/data/sources/local/word_search_ranking_cache.dart'
    as _i458;
import 'package:iumec/data/sources/remote/app_config_remote_data_source.dart'
    as _i273;
import 'package:iumec/data/sources/remote/appointment_remote_data_source.dart'
    as _i98;
import 'package:iumec/data/sources/remote/attendance_remote_data_source.dart'
    as _i890;
import 'package:iumec/data/sources/remote/auth_remote_data_source.dart'
    as _i745;
import 'package:iumec/data/sources/remote/chat_extras_remote_data_source.dart'
    as _i903;
import 'package:iumec/data/sources/remote/chat_polls_remote_data_source.dart'
    as _i898;
import 'package:iumec/data/sources/remote/chat_realtime_remote_data_source.dart'
    as _i811;
import 'package:iumec/data/sources/remote/church_remote_data_source.dart'
    as _i175;
import 'package:iumec/data/sources/remote/course_assessment_remote_data_source.dart'
    as _i163;
import 'package:iumec/data/sources/remote/course_remote_data_source.dart'
    as _i961;
import 'package:iumec/data/sources/remote/daily_challenge_competition_remote_data_source.dart'
    as _i495;
import 'package:iumec/data/sources/remote/daily_challenge_remote_data_source.dart'
    as _i88;
import 'package:iumec/data/sources/remote/daily_verse_content_remote_data_source.dart'
    as _i729;
import 'package:iumec/data/sources/remote/daily_verse_engagement_remote_data_source.dart'
    as _i150;
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart'
    as _i178;
import 'package:iumec/data/sources/remote/daily_verse_video_uploader.dart'
    as _i378;
import 'package:iumec/data/sources/remote/digital_card_remote_data_source.dart'
    as _i155;
import 'package:iumec/data/sources/remote/event_store_remote_data_source.dart'
    as _i52;
import 'package:iumec/data/sources/remote/friend_challenge_remote_data_source.dart'
    as _i553;
import 'package:iumec/data/sources/remote/kids_checkin_remote_data_source.dart'
    as _i312;
import 'package:iumec/data/sources/remote/lesson_comment_remote_data_source.dart'
    as _i877;
import 'package:iumec/data/sources/remote/member_auth_remote_data_source.dart'
    as _i834;
import 'package:iumec/data/sources/remote/member_avatar_remote_data_source.dart'
    as _i726;
import 'package:iumec/data/sources/remote/member_chat_remote_data_source.dart'
    as _i566;
import 'package:iumec/data/sources/remote/member_community_remote_data_source.dart'
    as _i158;
import 'package:iumec/data/sources/remote/member_remote_data_source.dart'
    as _i390;
import 'package:iumec/data/sources/remote/member_settings_remote_data_source.dart'
    as _i751;
import 'package:iumec/data/sources/remote/news_engagement_remote_data_source.dart'
    as _i148;
import 'package:iumec/data/sources/remote/news_remote_data_source.dart'
    as _i424;
import 'package:iumec/data/sources/remote/offering_remote_data_source.dart'
    as _i682;
import 'package:iumec/data/sources/remote/pastoral_visit_remote_data_source.dart'
    as _i547;
import 'package:iumec/data/sources/remote/prayer_request_remote_data_source.dart'
    as _i156;
import 'package:iumec/data/sources/remote/prayer_wall_remote_data_source.dart'
    as _i214;
import 'package:iumec/data/sources/remote/push_notification_remote_data_source.dart'
    as _i259;
import 'package:iumec/data/sources/remote/pusher_socket.dart' as _i498;
import 'package:iumec/data/sources/remote/reading_plan_remote_data_source.dart'
    as _i157;
import 'package:iumec/data/sources/remote/sermon_remote_data_source.dart'
    as _i676;
import 'package:iumec/data/sources/remote/small_group_remote_data_source.dart'
    as _i713;
import 'package:iumec/data/sources/remote/statistics_remote_data_source.dart'
    as _i905;
import 'package:iumec/data/sources/remote/team_channel_remote_data_source.dart'
    as _i838;
import 'package:iumec/data/sources/remote/testimony_remote_data_source.dart'
    as _i798;
import 'package:iumec/data/sources/remote/volunteer_remote_data_source.dart'
    as _i538;
import 'package:iumec/data/sources/remote/volunteering_config_remote_data_source.dart'
    as _i772;
import 'package:iumec/data/sources/remote/word_search_remote_data_source.dart'
    as _i176;
import 'package:iumec/data/sources/remote/worship_agenda_remote_data_source.dart'
    as _i45;
import 'package:iumec/data/sources/remote/worship_api.dart' as _i304;
import 'package:iumec/data/sources/remote/worship_chat_remote_data_source.dart'
    as _i313;
import 'package:iumec/data/sources/remote/worship_organize_remote_data_source.dart'
    as _i971;
import 'package:iumec/data/sources/remote/worship_plan_remote_data_source.dart'
    as _i702;
import 'package:iumec/data/sources/remote/worship_songs_remote_data_source.dart'
    as _i372;
import 'package:iumec/data/sources/remote/worship_templates_remote_data_source.dart'
    as _i115;
import 'package:iumec/domain/repositories/app_config_repository.dart' as _i539;
import 'package:iumec/domain/repositories/app_settings_repository.dart'
    as _i341;
import 'package:iumec/domain/repositories/appointment_repository.dart' as _i837;
import 'package:iumec/domain/repositories/attendance_repository.dart' as _i614;
import 'package:iumec/domain/repositories/auth_repository.dart' as _i8;
import 'package:iumec/domain/repositories/chat_extras_repository.dart' as _i392;
import 'package:iumec/domain/repositories/chat_polls_repository.dart' as _i997;
import 'package:iumec/domain/repositories/chat_realtime_repository.dart'
    as _i63;
import 'package:iumec/domain/repositories/church_repository.dart' as _i636;
import 'package:iumec/domain/repositories/course_assessment_repository.dart'
    as _i370;
import 'package:iumec/domain/repositories/course_repository.dart' as _i872;
import 'package:iumec/domain/repositories/daily_challenge_competition_repository.dart'
    as _i440;
import 'package:iumec/domain/repositories/daily_challenge_repository.dart'
    as _i383;
import 'package:iumec/domain/repositories/daily_verse_engagement_repository.dart'
    as _i425;
import 'package:iumec/domain/repositories/daily_verse_live_repository.dart'
    as _i279;
import 'package:iumec/domain/repositories/daily_verse_repository.dart' as _i563;
import 'package:iumec/domain/repositories/daily_verse_video_cache.dart'
    as _i918;
import 'package:iumec/domain/repositories/digital_card_repository.dart'
    as _i780;
import 'package:iumec/domain/repositories/emoji_repository.dart' as _i749;
import 'package:iumec/domain/repositories/event_store_repository.dart' as _i487;
import 'package:iumec/domain/repositories/friend_challenge_repository.dart'
    as _i1012;
import 'package:iumec/domain/repositories/game_sound_repository.dart' as _i1068;
import 'package:iumec/domain/repositories/kids_checkin_repository.dart'
    as _i189;
import 'package:iumec/domain/repositories/lesson_comment_repository.dart'
    as _i758;
import 'package:iumec/domain/repositories/member_auth_repository.dart' as _i569;
import 'package:iumec/domain/repositories/member_avatar_cache.dart' as _i198;
import 'package:iumec/domain/repositories/member_avatar_repository.dart'
    as _i126;
import 'package:iumec/domain/repositories/member_chat_repository.dart' as _i731;
import 'package:iumec/domain/repositories/member_community_repository.dart'
    as _i1048;
import 'package:iumec/domain/repositories/member_repository.dart' as _i210;
import 'package:iumec/domain/repositories/member_settings_repository.dart'
    as _i1058;
import 'package:iumec/domain/repositories/metronome_repository.dart' as _i902;
import 'package:iumec/domain/repositories/news_engagement_repository.dart'
    as _i180;
import 'package:iumec/domain/repositories/news_live_repository.dart' as _i541;
import 'package:iumec/domain/repositories/news_repository.dart' as _i1039;
import 'package:iumec/domain/repositories/offering_repository.dart' as _i449;
import 'package:iumec/domain/repositories/pastoral_visit_repository.dart'
    as _i136;
import 'package:iumec/domain/repositories/prayer_request_repository.dart'
    as _i377;
import 'package:iumec/domain/repositories/prayer_wall_repository.dart' as _i952;
import 'package:iumec/domain/repositories/push_notification_repository.dart'
    as _i258;
import 'package:iumec/domain/repositories/reading_plan_repository.dart'
    as _i795;
import 'package:iumec/domain/repositories/sermon_repository.dart' as _i79;
import 'package:iumec/domain/repositories/small_group_repository.dart' as _i109;
import 'package:iumec/domain/repositories/statistics_repository.dart' as _i1000;
import 'package:iumec/domain/repositories/team_channel_repository.dart' as _i50;
import 'package:iumec/domain/repositories/testimony_repository.dart' as _i501;
import 'package:iumec/domain/repositories/volunteer_repository.dart' as _i1056;
import 'package:iumec/domain/repositories/volunteering_config_repository.dart'
    as _i261;
import 'package:iumec/domain/repositories/word_search_repository.dart' as _i36;
import 'package:iumec/domain/repositories/worship_access_repository.dart'
    as _i1066;
import 'package:iumec/domain/repositories/worship_agenda_repository.dart'
    as _i35;
import 'package:iumec/domain/repositories/worship_chat_repository.dart' as _i28;
import 'package:iumec/domain/repositories/worship_organize_repository.dart'
    as _i190;
import 'package:iumec/domain/repositories/worship_plan_repository.dart'
    as _i444;
import 'package:iumec/domain/repositories/worship_songs_repository.dart'
    as _i854;
import 'package:iumec/domain/repositories/worship_templates_repository.dart'
    as _i16;
import 'package:iumec/domain/usecases/add_daily_verse_comment_usecase.dart'
    as _i809;
import 'package:iumec/domain/usecases/add_family_member_usecase.dart' as _i129;
import 'package:iumec/domain/usecases/add_kid_pickup_person_usecase.dart'
    as _i706;
import 'package:iumec/domain/usecases/add_kid_usecase.dart' as _i168;
import 'package:iumec/domain/usecases/add_team_members_usecase.dart' as _i873;
import 'package:iumec/domain/usecases/add_worship_song_file_usecase.dart'
    as _i742;
import 'package:iumec/domain/usecases/approve_small_group_member_usecase.dart'
    as _i427;
import 'package:iumec/domain/usecases/archive_prayer_request_usecase.dart'
    as _i335;
import 'package:iumec/domain/usecases/auto_check_in_attendance_usecase.dart'
    as _i867;
import 'package:iumec/domain/usecases/cache_daily_verse_engagement_usecase.dart'
    as _i542;
import 'package:iumec/domain/usecases/cancel_appointment_usecase.dart' as _i281;
import 'package:iumec/domain/usecases/cancel_event_order_usecase.dart' as _i127;
import 'package:iumec/domain/usecases/cancel_volunteer_enrollment_usecase.dart'
    as _i15;
import 'package:iumec/domain/usecases/change_chat_photo_usecase.dart' as _i393;
import 'package:iumec/domain/usecases/change_worship_song_key_usecase.dart'
    as _i592;
import 'package:iumec/domain/usecases/chat_polls_usecase.dart' as _i228;
import 'package:iumec/domain/usecases/choose_avatar_initials_usecase.dart'
    as _i277;
import 'package:iumec/domain/usecases/choose_avatar_preset_usecase.dart'
    as _i794;
import 'package:iumec/domain/usecases/complete_course_lesson_usecase.dart'
    as _i169;
import 'package:iumec/domain/usecases/complete_reading_plan_day_usecase.dart'
    as _i347;
import 'package:iumec/domain/usecases/confirm_member_contact_change_usecase.dart'
    as _i69;
import 'package:iumec/domain/usecases/copy_worship_song_usecase.dart' as _i17;
import 'package:iumec/domain/usecases/create_appointment_usecase.dart' as _i484;
import 'package:iumec/domain/usecases/create_attendance_usecase.dart' as _i431;
import 'package:iumec/domain/usecases/create_event_order_usecase.dart' as _i54;
import 'package:iumec/domain/usecases/create_member_channel_usecase.dart'
    as _i913;
import 'package:iumec/domain/usecases/create_offering_checkout_usecase.dart'
    as _i1057;
import 'package:iumec/domain/usecases/create_pastoral_visit_usecase.dart'
    as _i928;
import 'package:iumec/domain/usecases/create_prayer_request_usecase.dart'
    as _i962;
import 'package:iumec/domain/usecases/create_testimony_usecase.dart' as _i607;
import 'package:iumec/domain/usecases/create_volunteer_enrollment_usecase.dart'
    as _i375;
import 'package:iumec/domain/usecases/create_worship_unavailability_usecase.dart'
    as _i453;
import 'package:iumec/domain/usecases/daily_challenge_competition_usecases.dart'
    as _i285;
import 'package:iumec/domain/usecases/delete_daily_verse_comment_usecase.dart'
    as _i773;
import 'package:iumec/domain/usecases/delete_lesson_comment_usecase.dart'
    as _i689;
import 'package:iumec/domain/usecases/delete_member_channel_usecase.dart'
    as _i599;
import 'package:iumec/domain/usecases/delete_news_comment_usecase.dart'
    as _i317;
import 'package:iumec/domain/usecases/delete_worship_chat_message_usecase.dart'
    as _i249;
import 'package:iumec/domain/usecases/delete_worship_chat_usecase.dart'
    as _i162;
import 'package:iumec/domain/usecases/delete_worship_plan_usecase.dart'
    as _i813;
import 'package:iumec/domain/usecases/delete_worship_song_file_usecase.dart'
    as _i287;
import 'package:iumec/domain/usecases/delete_worship_song_folder_usecase.dart'
    as _i827;
import 'package:iumec/domain/usecases/delete_worship_unavailability_usecase.dart'
    as _i41;
import 'package:iumec/domain/usecases/edit_worship_chat_message_usecase.dart'
    as _i385;
import 'package:iumec/domain/usecases/encourage_testimony_usecase.dart'
    as _i286;
import 'package:iumec/domain/usecases/enroll_course_usecase.dart' as _i817;
import 'package:iumec/domain/usecases/friend_challenge_usecases.dart' as _i456;
import 'package:iumec/domain/usecases/get_active_kids_checkins_usecase.dart'
    as _i46;
import 'package:iumec/domain/usecases/get_app_config_usecase.dart' as _i457;
import 'package:iumec/domain/usecases/get_app_settings_usecase.dart' as _i199;
import 'package:iumec/domain/usecases/get_appointment_categories_usecase.dart'
    as _i510;
import 'package:iumec/domain/usecases/get_appointment_detail_usecase.dart'
    as _i572;
import 'package:iumec/domain/usecases/get_appointments_paged_usecase.dart'
    as _i615;
import 'package:iumec/domain/usecases/get_area_charts_usecase.dart' as _i587;
import 'package:iumec/domain/usecases/get_assessment_result_usecase.dart'
    as _i896;
import 'package:iumec/domain/usecases/get_attendance_detail_usecase.dart'
    as _i933;
import 'package:iumec/domain/usecases/get_attendance_summary_usecase.dart'
    as _i364;
import 'package:iumec/domain/usecases/get_attendances_paged_usecase.dart'
    as _i906;
import 'package:iumec/domain/usecases/get_auto_attendance_context_usecase.dart'
    as _i567;
import 'package:iumec/domain/usecases/get_available_slots_usecase.dart'
    as _i528;
import 'package:iumec/domain/usecases/get_avatar_presets_usecase.dart' as _i597;
import 'package:iumec/domain/usecases/get_cached_daily_verse_video_usecase.dart'
    as _i87;
import 'package:iumec/domain/usecases/get_channel_people_usecase.dart' as _i130;
import 'package:iumec/domain/usecases/get_chat_member_profile_usecase.dart'
    as _i664;
import 'package:iumec/domain/usecases/get_chat_stickers_usecase.dart' as _i291;
import 'package:iumec/domain/usecases/get_church_planning_usecase.dart'
    as _i321;
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart' as _i924;
import 'package:iumec/domain/usecases/get_churches_usecase.dart' as _i70;
import 'package:iumec/domain/usecases/get_course_certificate_usecase.dart'
    as _i994;
import 'package:iumec/domain/usecases/get_course_detail_usecase.dart' as _i48;
import 'package:iumec/domain/usecases/get_courses_usecase.dart' as _i577;
import 'package:iumec/domain/usecases/get_current_user_usecase.dart' as _i229;
import 'package:iumec/domain/usecases/get_daily_challenge_badges_usecase.dart'
    as _i266;
import 'package:iumec/domain/usecases/get_daily_challenge_groups_usecase.dart'
    as _i407;
import 'package:iumec/domain/usecases/get_daily_challenge_history_usecase.dart'
    as _i949;
import 'package:iumec/domain/usecases/get_daily_challenge_league_usecase.dart'
    as _i65;
import 'package:iumec/domain/usecases/get_daily_challenge_missions_usecase.dart'
    as _i863;
import 'package:iumec/domain/usecases/get_daily_challenge_progress_usecase.dart'
    as _i459;
import 'package:iumec/domain/usecases/get_daily_challenge_question_usecase.dart'
    as _i777;
import 'package:iumec/domain/usecases/get_daily_challenge_ranking_usecase.dart'
    as _i700;
import 'package:iumec/domain/usecases/get_daily_challenge_stats_usecase.dart'
    as _i416;
import 'package:iumec/domain/usecases/get_daily_challenge_streak_usecase.dart'
    as _i651;
import 'package:iumec/domain/usecases/get_daily_challenge_today_usecase.dart'
    as _i216;
import 'package:iumec/domain/usecases/get_daily_verse_comments_usecase.dart'
    as _i476;
import 'package:iumec/domain/usecases/get_daily_verse_engagement_usecase.dart'
    as _i892;
import 'package:iumec/domain/usecases/get_digital_card_usecase.dart' as _i463;
import 'package:iumec/domain/usecases/get_emoji_catalog_usecase.dart' as _i149;
import 'package:iumec/domain/usecases/get_emoji_preferences_usecase.dart'
    as _i644;
import 'package:iumec/domain/usecases/get_event_store_usecase.dart' as _i611;
import 'package:iumec/domain/usecases/get_game_sound_settings_usecase.dart'
    as _i154;
import 'package:iumec/domain/usecases/get_kid_pickup_people_usecase.dart'
    as _i613;
import 'package:iumec/domain/usecases/get_kids_family_usecase.dart' as _i756;
import 'package:iumec/domain/usecases/get_kids_services_usecase.dart' as _i861;
import 'package:iumec/domain/usecases/get_lesson_comments_usecase.dart'
    as _i574;
import 'package:iumec/domain/usecases/get_member_birthdays_usecase.dart'
    as _i968;
import 'package:iumec/domain/usecases/get_member_chat_settings_usecase.dart'
    as _i191;
import 'package:iumec/domain/usecases/get_member_full_profile_usecase.dart'
    as _i44;
import 'package:iumec/domain/usecases/get_member_purchases_usecase.dart'
    as _i137;
import 'package:iumec/domain/usecases/get_member_statistics_usecase.dart'
    as _i504;
import 'package:iumec/domain/usecases/get_metronome_settings_usecase.dart'
    as _i73;
import 'package:iumec/domain/usecases/get_my_course_enrollments_usecase.dart'
    as _i246;
import 'package:iumec/domain/usecases/get_my_daily_verses_usecase.dart'
    as _i227;
import 'package:iumec/domain/usecases/get_news_comments_usecase.dart' as _i535;
import 'package:iumec/domain/usecases/get_news_detail_usecase.dart' as _i238;
import 'package:iumec/domain/usecases/get_news_paged_usecase.dart' as _i502;
import 'package:iumec/domain/usecases/get_next_worship_service_usecase.dart'
    as _i557;
import 'package:iumec/domain/usecases/get_offering_categories_usecase.dart'
    as _i618;
import 'package:iumec/domain/usecases/get_pastoral_visits_usecase.dart' as _i74;
import 'package:iumec/domain/usecases/get_pending_events_usecase.dart' as _i333;
import 'package:iumec/domain/usecases/get_pending_services_usecase.dart'
    as _i940;
import 'package:iumec/domain/usecases/get_pray_queue_usecase.dart' as _i31;
import 'package:iumec/domain/usecases/get_prayer_encouragements_usecase.dart'
    as _i1070;
import 'package:iumec/domain/usecases/get_prayer_requests_usecase.dart'
    as _i575;
import 'package:iumec/domain/usecases/get_prayer_updates_usecase.dart' as _i766;
import 'package:iumec/domain/usecases/get_prayer_wall_settings_usecase.dart'
    as _i161;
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
import 'package:iumec/domain/usecases/get_team_candidates_usecase.dart'
    as _i346;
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
import 'package:iumec/domain/usecases/get_worship_access_usecase.dart' as _i40;
import 'package:iumec/domain/usecases/get_worship_assignments_usecase.dart'
    as _i857;
import 'package:iumec/domain/usecases/get_worship_chat_messages_usecase.dart'
    as _i815;
import 'package:iumec/domain/usecases/get_worship_chats_usecase.dart' as _i230;
import 'package:iumec/domain/usecases/get_worship_plan_usecase.dart' as _i761;
import 'package:iumec/domain/usecases/get_worship_song_chart_usecase.dart'
    as _i297;
import 'package:iumec/domain/usecases/get_worship_song_facets_usecase.dart'
    as _i696;
import 'package:iumec/domain/usecases/get_worship_song_files_usecase.dart'
    as _i974;
import 'package:iumec/domain/usecases/get_worship_song_folders_usecase.dart'
    as _i460;
import 'package:iumec/domain/usecases/get_worship_song_preferences_usecase.dart'
    as _i1011;
import 'package:iumec/domain/usecases/get_worship_song_usecase.dart' as _i825;
import 'package:iumec/domain/usecases/get_worship_songs_usecase.dart' as _i638;
import 'package:iumec/domain/usecases/get_worship_unavailabilities_usecase.dart'
    as _i398;
import 'package:iumec/domain/usecases/import_worship_songs_usecase.dart'
    as _i862;
import 'package:iumec/domain/usecases/join_small_group_usecase.dart' as _i858;
import 'package:iumec/domain/usecases/leave_small_group_usecase.dart' as _i733;
import 'package:iumec/domain/usecases/login_usecase.dart' as _i303;
import 'package:iumec/domain/usecases/logout_usecase.dart' as _i1055;
import 'package:iumec/domain/usecases/mark_prayer_answered_usecase.dart'
    as _i170;
import 'package:iumec/domain/usecases/mark_worship_chat_read_usecase.dart'
    as _i503;
import 'package:iumec/domain/usecases/open_worship_chat_subject_usecase.dart'
    as _i687;
import 'package:iumec/domain/usecases/post_lesson_comment_usecase.dart'
    as _i422;
import 'package:iumec/domain/usecases/post_news_comment_usecase.dart' as _i573;
import 'package:iumec/domain/usecases/post_prayer_encouragement_usecase.dart'
    as _i782;
import 'package:iumec/domain/usecases/post_prayer_update_usecase.dart' as _i642;
import 'package:iumec/domain/usecases/pre_checkin_kids_usecase.dart' as _i816;
import 'package:iumec/domain/usecases/publish_worship_plan_usecase.dart'
    as _i521;
import 'package:iumec/domain/usecases/react_to_worship_chat_message_usecase.dart'
    as _i637;
import 'package:iumec/domain/usecases/record_course_lesson_video_view_usecase.dart'
    as _i506;
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart'
    as _i721;
import 'package:iumec/domain/usecases/record_small_group_session_usecase.dart'
    as _i80;
import 'package:iumec/domain/usecases/register_device_token_usecase.dart'
    as _i590;
import 'package:iumec/domain/usecases/register_member_usecase.dart' as _i728;
import 'package:iumec/domain/usecases/remove_family_member_usecase.dart'
    as _i944;
import 'package:iumec/domain/usecases/remove_kid_pickup_person_usecase.dart'
    as _i655;
import 'package:iumec/domain/usecases/remove_member_avatar_usecase.dart'
    as _i894;
import 'package:iumec/domain/usecases/remove_team_member_usecase.dart' as _i879;
import 'package:iumec/domain/usecases/rename_member_channel_usecase.dart'
    as _i200;
import 'package:iumec/domain/usecases/rename_worship_song_file_usecase.dart'
    as _i282;
import 'package:iumec/domain/usecases/renew_prayer_request_usecase.dart'
    as _i505;
import 'package:iumec/domain/usecases/request_donation_certificate_usecase.dart'
    as _i966;
import 'package:iumec/domain/usecases/request_member_contact_change_usecase.dart'
    as _i888;
import 'package:iumec/domain/usecases/reschedule_appointment_usecase.dart'
    as _i29;
import 'package:iumec/domain/usecases/reset_worship_song_preferences_usecase.dart'
    as _i889;
import 'package:iumec/domain/usecases/resolve_lesson_comment_usecase.dart'
    as _i128;
import 'package:iumec/domain/usecases/respond_kid_alert_usecase.dart' as _i663;
import 'package:iumec/domain/usecases/respond_worship_assignment_usecase.dart'
    as _i823;
import 'package:iumec/domain/usecases/save_emoji_preferences_usecase.dart'
    as _i1050;
import 'package:iumec/domain/usecases/save_game_sound_settings_usecase.dart'
    as _i556;
import 'package:iumec/domain/usecases/save_language_code_usecase.dart' as _i3;
import 'package:iumec/domain/usecases/save_metronome_settings_usecase.dart'
    as _i117;
import 'package:iumec/domain/usecases/save_theme_mode_usecase.dart' as _i963;
import 'package:iumec/domain/usecases/save_worship_member_preferences_usecase.dart'
    as _i113;
import 'package:iumec/domain/usecases/save_worship_setlist_usecase.dart'
    as _i511;
import 'package:iumec/domain/usecases/save_worship_song_folder_usecase.dart'
    as _i998;
import 'package:iumec/domain/usecases/save_worship_song_preferences_usecase.dart'
    as _i840;
import 'package:iumec/domain/usecases/save_worship_song_usecase.dart' as _i500;
import 'package:iumec/domain/usecases/search_emojis_usecase.dart' as _i790;
import 'package:iumec/domain/usecases/search_worship_songs_usecase.dart'
    as _i1024;
import 'package:iumec/domain/usecases/send_chat_typing_usecase.dart' as _i920;
import 'package:iumec/domain/usecases/send_worship_chat_message_usecase.dart'
    as _i9;
import 'package:iumec/domain/usecases/set_daily_verse_reaction_usecase.dart'
    as _i284;
import 'package:iumec/domain/usecases/set_news_comment_liked_usecase.dart'
    as _i197;
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart' as _i351;
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart' as _i981;
import 'package:iumec/domain/usecases/set_worship_song_favorite_usecase.dart'
    as _i62;
import 'package:iumec/domain/usecases/share_daily_verse_usecase.dart' as _i426;
import 'package:iumec/domain/usecases/share_news_usecase.dart' as _i110;
import 'package:iumec/domain/usecases/start_assessment_attempt_usecase.dart'
    as _i812;
import 'package:iumec/domain/usecases/start_member_direct_usecase.dart' as _i77;
import 'package:iumec/domain/usecases/start_reading_plan_usecase.dart' as _i548;
import 'package:iumec/domain/usecases/submit_assessment_attempt_usecase.dart'
    as _i743;
import 'package:iumec/domain/usecases/submit_daily_challenge_answer_usecase.dart'
    as _i320;
import 'package:iumec/domain/usecases/toggle_pray_usecase.dart' as _i935;
import 'package:iumec/domain/usecases/unregister_device_token_usecase.dart'
    as _i412;
import 'package:iumec/domain/usecases/update_kid_care_usecase.dart' as _i824;
import 'package:iumec/domain/usecases/update_kid_pickup_photo_usecase.dart'
    as _i389;
import 'package:iumec/domain/usecases/update_lesson_comment_usecase.dart'
    as _i167;
import 'package:iumec/domain/usecases/update_member_preferences_usecase.dart'
    as _i1069;
import 'package:iumec/domain/usecases/update_member_profile_usecase.dart'
    as _i345;
import 'package:iumec/domain/usecases/upload_avatar_photo_usecase.dart' as _i21;
import 'package:iumec/domain/usecases/verify_2fa_usecase.dart' as _i316;
import 'package:iumec/domain/usecases/watch_chat_conversation_usecase.dart'
    as _i891;
import 'package:iumec/domain/usecases/watch_chat_inbox_usecase.dart' as _i1013;
import 'package:iumec/domain/usecases/watch_daily_verse_usecase.dart' as _i283;
import 'package:iumec/domain/usecases/watch_member_online_usecase.dart'
    as _i119;
import 'package:iumec/domain/usecases/watch_news_usecase.dart' as _i490;
import 'package:iumec/domain/usecases/word_search_usecases.dart' as _i550;
import 'package:iumec/domain/usecases/worship_organize/add_worship_group_usecase.dart'
    as _i461;
import 'package:iumec/domain/usecases/worship_organize/add_worship_organizer_usecase.dart'
    as _i410;
import 'package:iumec/domain/usecases/worship_organize/assign_schedule_person_usecase.dart'
    as _i464;
import 'package:iumec/domain/usecases/worship_organize/create_schedule_plan_usecase.dart'
    as _i762;
import 'package:iumec/domain/usecases/worship_organize/delete_worship_position_usecase.dart'
    as _i433;
import 'package:iumec/domain/usecases/worship_organize/list_available_teams_usecase.dart'
    as _i993;
import 'package:iumec/domain/usecases/worship_organize/list_plan_availability_usecase.dart'
    as _i886;
import 'package:iumec/domain/usecases/worship_organize/list_plan_sources_usecase.dart'
    as _i49;
import 'package:iumec/domain/usecases/worship_organize/list_schedule_plans_usecase.dart'
    as _i338;
import 'package:iumec/domain/usecases/worship_organize/list_worship_groups_usecase.dart'
    as _i864;
import 'package:iumec/domain/usecases/worship_organize/list_worship_organizers_usecase.dart'
    as _i66;
import 'package:iumec/domain/usecases/worship_organize/list_worship_positions_usecase.dart'
    as _i662;
import 'package:iumec/domain/usecases/worship_organize/load_schedule_plan_usecase.dart'
    as _i439;
import 'package:iumec/domain/usecases/worship_organize/publish_schedule_plan_usecase.dart'
    as _i720;
import 'package:iumec/domain/usecases/worship_organize/remove_schedule_person_usecase.dart'
    as _i747;
import 'package:iumec/domain/usecases/worship_organize/remove_worship_group_usecase.dart'
    as _i187;
import 'package:iumec/domain/usecases/worship_organize/remove_worship_organizer_usecase.dart'
    as _i514;
import 'package:iumec/domain/usecases/worship_organize/save_worship_position_usecase.dart'
    as _i10;
import 'package:iumec/domain/usecases/worship_templates/create_plan_from_template_usecase.dart'
    as _i1071;
import 'package:iumec/domain/usecases/worship_templates/delete_worship_reminder_rule_usecase.dart'
    as _i965;
import 'package:iumec/domain/usecases/worship_templates/delete_worship_template_usecase.dart'
    as _i520;
import 'package:iumec/domain/usecases/worship_templates/list_template_groups_usecase.dart'
    as _i808;
import 'package:iumec/domain/usecases/worship_templates/list_template_positions_usecase.dart'
    as _i938;
import 'package:iumec/domain/usecases/worship_templates/list_template_sources_usecase.dart'
    as _i775;
import 'package:iumec/domain/usecases/worship_templates/list_worship_reminder_rules_usecase.dart'
    as _i1043;
import 'package:iumec/domain/usecases/worship_templates/list_worship_templates_usecase.dart'
    as _i241;
import 'package:iumec/domain/usecases/worship_templates/save_worship_reminder_rule_usecase.dart'
    as _i703;
import 'package:iumec/domain/usecases/worship_templates/save_worship_template_usecase.dart'
    as _i581;
import 'package:iumec/presentation/providers/app_config_provider.dart' as _i160;
import 'package:iumec/presentation/providers/app_settings_provider.dart'
    as _i339;
import 'package:iumec/presentation/providers/appointment_detail_provider.dart'
    as _i603;
import 'package:iumec/presentation/providers/assessment_attempt_provider.dart'
    as _i797;
import 'package:iumec/presentation/providers/attendance_calendar_provider.dart'
    as _i921;
import 'package:iumec/presentation/providers/attendance_detail_provider.dart'
    as _i2;
import 'package:iumec/presentation/providers/auth_provider.dart' as _i643;
import 'package:iumec/presentation/providers/auto_attendance_provider.dart'
    as _i1023;
import 'package:iumec/presentation/providers/church_planning_provider.dart'
    as _i482;
import 'package:iumec/presentation/providers/church_selector_provider.dart'
    as _i786;
import 'package:iumec/presentation/providers/churches_directory_provider.dart'
    as _i188;
import 'package:iumec/presentation/providers/churches_provider.dart' as _i911;
import 'package:iumec/presentation/providers/courses_provider.dart' as _i767;
import 'package:iumec/presentation/providers/daily_challenge_competition_provider.dart'
    as _i371;
import 'package:iumec/presentation/providers/daily_challenge_extras_provider.dart'
    as _i893;
import 'package:iumec/presentation/providers/daily_challenge_game_details_provider.dart'
    as _i423;
import 'package:iumec/presentation/providers/daily_challenge_game_provider.dart'
    as _i94;
import 'package:iumec/presentation/providers/daily_challenge_provider.dart'
    as _i151;
import 'package:iumec/presentation/providers/daily_verse_assignment_provider.dart'
    as _i201;
import 'package:iumec/presentation/providers/daily_verse_comments_provider.dart'
    as _i666;
import 'package:iumec/presentation/providers/daily_verse_engagement_provider.dart'
    as _i7;
import 'package:iumec/presentation/providers/daily_verse_provider.dart'
    as _i477;
import 'package:iumec/presentation/providers/daily_verse_submit_provider.dart'
    as _i779;
import 'package:iumec/presentation/providers/digital_card_provider.dart'
    as _i665;
import 'package:iumec/presentation/providers/emoji_picker_provider.dart'
    as _i763;
import 'package:iumec/presentation/providers/event_store_provider.dart'
    as _i631;
import 'package:iumec/presentation/providers/events_provider.dart' as _i540;
import 'package:iumec/presentation/providers/friend_challenge_provider.dart'
    as _i596;
import 'package:iumec/presentation/providers/game_sound_provider.dart' as _i429;
import 'package:iumec/presentation/providers/home_community_provider.dart'
    as _i450;
import 'package:iumec/presentation/providers/kid_pickup_people_provider.dart'
    as _i42;
import 'package:iumec/presentation/providers/kids_checkin_provider.dart'
    as _i367;
import 'package:iumec/presentation/providers/lesson_discussion_provider.dart'
    as _i1027;
import 'package:iumec/presentation/providers/member_avatar_provider.dart'
    as _i466;
import 'package:iumec/presentation/providers/member_birthday_provider.dart'
    as _i732;
import 'package:iumec/presentation/providers/member_community_provider.dart'
    as _i353;
import 'package:iumec/presentation/providers/member_online_presence.dart'
    as _i972;
import 'package:iumec/presentation/providers/member_purchases_provider.dart'
    as _i645;
import 'package:iumec/presentation/providers/member_session_provider.dart'
    as _i23;
import 'package:iumec/presentation/providers/member_settings_provider.dart'
    as _i166;
import 'package:iumec/presentation/providers/metronome_provider.dart' as _i68;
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
import 'package:iumec/presentation/providers/news_comments_provider.dart'
    as _i486;
import 'package:iumec/presentation/providers/news_detail_provider.dart' as _i47;
import 'package:iumec/presentation/providers/news_engagement_provider.dart'
    as _i51;
import 'package:iumec/presentation/providers/news_provider.dart' as _i213;
import 'package:iumec/presentation/providers/offerings_provider.dart' as _i114;
import 'package:iumec/presentation/providers/pastoral_visits_provider.dart'
    as _i330;
import 'package:iumec/presentation/providers/pending_attendance_provider.dart'
    as _i580;
import 'package:iumec/presentation/providers/pray_now_provider.dart' as _i1042;
import 'package:iumec/presentation/providers/prayer_detail_provider.dart'
    as _i336;
import 'package:iumec/presentation/providers/prayer_requests_provider.dart'
    as _i868;
import 'package:iumec/presentation/providers/prayer_wall_provider.dart'
    as _i783;
import 'package:iumec/presentation/providers/reading_plans_provider.dart'
    as _i193;
import 'package:iumec/presentation/providers/registration_provider.dart'
    as _i604;
import 'package:iumec/presentation/providers/sermons_provider.dart' as _i937;
import 'package:iumec/presentation/providers/small_groups_provider.dart'
    as _i376;
import 'package:iumec/presentation/providers/statistics_provider.dart'
    as _i1030;
import 'package:iumec/presentation/providers/team_candidates_provider.dart'
    as _i432;
import 'package:iumec/presentation/providers/team_people_provider.dart'
    as _i499;
import 'package:iumec/presentation/providers/testimonies_provider.dart'
    as _i617;
import 'package:iumec/presentation/providers/volunteer_opportunities_provider.dart'
    as _i1001;
import 'package:iumec/presentation/providers/volunteer_opportunity_detail_provider.dart'
    as _i691;
import 'package:iumec/presentation/providers/volunteering_config_provider.dart'
    as _i916;
import 'package:iumec/presentation/providers/word_search_game_provider.dart'
    as _i1040;
import 'package:iumec/presentation/providers/word_search_map_provider.dart'
    as _i315;
import 'package:iumec/presentation/providers/word_search_ranking_provider.dart'
    as _i485;
import 'package:iumec/presentation/providers/worship_access_provider.dart'
    as _i646;
import 'package:iumec/presentation/providers/worship_agenda_provider.dart'
    as _i186;
import 'package:iumec/presentation/providers/worship_chart_provider.dart'
    as _i470;
import 'package:iumec/presentation/providers/worship_chats_provider.dart'
    as _i835;
import 'package:iumec/presentation/providers/worship_conversation_provider.dart'
    as _i373;
import 'package:iumec/presentation/providers/worship_next_service_provider.dart'
    as _i1002;
import 'package:iumec/presentation/providers/worship_organize_provider.dart'
    as _i177;
import 'package:iumec/presentation/providers/worship_organizers_provider.dart'
    as _i417;
import 'package:iumec/presentation/providers/worship_plan_provider.dart'
    as _i852;
import 'package:iumec/presentation/providers/worship_reminder_rules_provider.dart'
    as _i326;
import 'package:iumec/presentation/providers/worship_schedule_editor_provider.dart'
    as _i904;
import 'package:iumec/presentation/providers/worship_scheduling_provider.dart'
    as _i434;
import 'package:iumec/presentation/providers/worship_setlist_editor_provider.dart'
    as _i379;
import 'package:iumec/presentation/providers/worship_settings_provider.dart'
    as _i123;
import 'package:iumec/presentation/providers/worship_song_files_provider.dart'
    as _i774;
import 'package:iumec/presentation/providers/worship_songs_provider.dart'
    as _i1006;
import 'package:iumec/presentation/providers/worship_template_form_provider.dart'
    as _i250;
import 'package:iumec/presentation/providers/worship_templates_provider.dart'
    as _i181;
import 'package:iumec/presentation/providers/worship_unavailability_provider.dart'
    as _i561;
import 'package:iumec/services/event_api_service.dart' as _i179;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i814.MetronomeEngine>(() => _i814.MetronomeEngine());
    gh.lazySingleton<_i411.DeviceLocationService>(
      () => _i411.DeviceLocationService(),
    );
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
    gh.lazySingleton<_i280.DailyVerseTodayCache>(
      () => const _i280.DailyVerseTodayCache(),
    );
    gh.lazySingleton<_i996.EmojiLocalDataSource>(
      () => _i996.EmojiLocalDataSource(),
    );
    gh.lazySingleton<_i717.GameSoundLocalDataSource>(
      () => const _i717.GameSoundLocalDataSource(),
    );
    gh.lazySingleton<_i446.MetronomeLocalDataSource>(
      () => const _i446.MetronomeLocalDataSource(),
    );
    gh.lazySingleton<_i458.WordSearchRankingCache>(
      () => const _i458.WordSearchRankingCache(),
    );
    gh.lazySingleton<_i498.PusherSocket>(() => _i498.PusherSocket());
    gh.lazySingleton<_i790.SearchEmojisUseCase>(
      () => const _i790.SearchEmojisUseCase(),
    );
    gh.lazySingleton<_i198.MemberAvatarCache>(
      () => const _i331.MemberAvatarCacheImpl(),
    );
    gh.lazySingleton<_i1068.GameSoundRepository>(
      () =>
          _i1018.GameSoundRepositoryImpl(gh<_i717.GameSoundLocalDataSource>()),
    );
    gh.lazySingleton<_i749.EmojiRepository>(
      () => _i251.EmojiRepositoryImpl(gh<_i996.EmojiLocalDataSource>()),
    );
    gh.lazySingleton<_i918.DailyVerseVideoCache>(
      () => const _i26.DailyVerseVideoCacheImpl(),
    );
    gh.lazySingleton<_i902.MetronomeRepository>(
      () => _i594.MetronomeRepositoryImpl(gh<_i446.MetronomeLocalDataSource>()),
    );
    gh.factory<_i188.ChurchesDirectoryProvider>(
      () => _i188.ChurchesDirectoryProvider(gh<_i411.DeviceLocationService>()),
    );
    gh.lazySingleton<_i341.AppSettingsRepository>(
      () => _i334.AppSettingsRepositoryImpl(
        gh<_i727.AppSettingsLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i149.GetEmojiCatalogUseCase>(
      () => _i149.GetEmojiCatalogUseCase(gh<_i749.EmojiRepository>()),
    );
    gh.lazySingleton<_i644.GetEmojiPreferencesUseCase>(
      () => _i644.GetEmojiPreferencesUseCase(gh<_i749.EmojiRepository>()),
    );
    gh.lazySingleton<_i1050.SaveEmojiPreferencesUseCase>(
      () => _i1050.SaveEmojiPreferencesUseCase(gh<_i749.EmojiRepository>()),
    );
    gh.lazySingleton<_i519.Client>(
      () => registerModule.httpClient(gh<_i833.MemberTokenStorage>()),
    );
    gh.lazySingleton<_i154.GetGameSoundSettingsUseCase>(
      () => _i154.GetGameSoundSettingsUseCase(gh<_i1068.GameSoundRepository>()),
    );
    gh.lazySingleton<_i556.SaveGameSoundSettingsUseCase>(
      () =>
          _i556.SaveGameSoundSettingsUseCase(gh<_i1068.GameSoundRepository>()),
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
    gh.lazySingleton<_i73.GetMetronomeSettingsUseCase>(
      () => _i73.GetMetronomeSettingsUseCase(gh<_i902.MetronomeRepository>()),
    );
    gh.lazySingleton<_i117.SaveMetronomeSettingsUseCase>(
      () => _i117.SaveMetronomeSettingsUseCase(gh<_i902.MetronomeRepository>()),
    );
    gh.factory<_i763.EmojiPickerProvider>(
      () => _i763.EmojiPickerProvider(
        gh<_i149.GetEmojiCatalogUseCase>(),
        gh<_i644.GetEmojiPreferencesUseCase>(),
        gh<_i1050.SaveEmojiPreferencesUseCase>(),
        gh<_i790.SearchEmojisUseCase>(),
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
    gh.lazySingleton<_i495.DailyChallengeCompetitionRemoteDataSource>(
      () => _i495.DailyChallengeCompetitionRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i88.DailyChallengeRemoteDataSource>(
      () => _i88.DailyChallengeRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i729.DailyVerseContentRemoteDataSource>(
      () => _i729.DailyVerseContentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i150.DailyVerseEngagementRemoteDataSource>(
      () => _i150.DailyVerseEngagementRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i178.DailyVerseRemoteDataSource>(
      () => _i178.DailyVerseRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i155.DigitalCardRemoteDataSource>(
      () => _i155.DigitalCardRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i553.FriendChallengeRemoteDataSource>(
      () => _i553.FriendChallengeRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i312.KidsCheckinRemoteDataSource>(
      () => _i312.KidsCheckinRemoteDataSource(gh<_i519.Client>()),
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
    gh.lazySingleton<_i214.PrayerWallRemoteDataSource>(
      () => _i214.PrayerWallRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i259.PushNotificationRemoteDataSource>(
      () => _i259.PushNotificationRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i157.ReadingPlanRemoteDataSource>(
      () => _i157.ReadingPlanRemoteDataSource(gh<_i519.Client>()),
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
    gh.lazySingleton<_i176.WordSearchRemoteDataSource>(
      () => _i176.WordSearchRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i304.WorshipApi>(
      () => _i304.WorshipApi(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i179.EventApiService>(
      () => _i179.EventApiService(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i1039.NewsRepository>(
      () => _i348.NewsRepositoryImpl(gh<_i424.NewsRemoteDataSource>()),
    );
    gh.factory<_i68.MetronomeProvider>(
      () => _i68.MetronomeProvider(
        gh<_i73.GetMetronomeSettingsUseCase>(),
        gh<_i117.SaveMetronomeSettingsUseCase>(),
        gh<_i814.MetronomeEngine>(),
      ),
    );
    gh.lazySingleton<_i952.PrayerWallRepository>(
      () => _i784.PrayerWallRepositoryImpl(
        gh<_i214.PrayerWallRemoteDataSource>(),
      ),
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
    gh.lazySingleton<_i163.CourseAssessmentRemoteDataSource>(
      () => _i163.CourseAssessmentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i52.EventStoreRemoteDataSource>(
      () => _i52.EventStoreRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i877.LessonCommentRemoteDataSource>(
      () => _i877.LessonCommentRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i726.MemberAvatarRemoteDataSource>(
      () => _i726.MemberAvatarRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i148.NewsEngagementRemoteDataSource>(
      () => _i148.NewsEngagementRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i383.DailyChallengeRepository>(
      () => _i159.DailyChallengeRepositoryImpl(
        gh<_i88.DailyChallengeRemoteDataSource>(),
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
    gh.lazySingleton<_i487.EventStoreRepository>(
      () =>
          _i746.EventStoreRepositoryImpl(gh<_i52.EventStoreRemoteDataSource>()),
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
    gh.lazySingleton<_i36.WordSearchRepository>(
      () => _i1061.WordSearchRepositoryImpl(
        gh<_i176.WordSearchRemoteDataSource>(),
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
    gh.lazySingleton<_i429.GameSoundProvider>(
      () => _i429.GameSoundProvider(
        gh<_i154.GetGameSoundSettingsUseCase>(),
        gh<_i556.SaveGameSoundSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i758.LessonCommentRepository>(
      () => _i318.LessonCommentRepositoryImpl(
        gh<_i877.LessonCommentRemoteDataSource>(),
      ),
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
    gh.lazySingleton<_i903.ChatExtrasRemoteDataSource>(
      () => _i903.ChatExtrasRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i898.ChatPollsRemoteDataSource>(
      () => _i898.ChatPollsRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i566.MemberChatRemoteDataSource>(
      () => _i566.MemberChatRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i838.TeamChannelRemoteDataSource>(
      () => _i838.TeamChannelRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i45.WorshipAgendaRemoteDataSource>(
      () => _i45.WorshipAgendaRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i313.WorshipChatRemoteDataSource>(
      () => _i313.WorshipChatRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i971.WorshipOrganizeRemoteDataSource>(
      () => _i971.WorshipOrganizeRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i702.WorshipPlanRemoteDataSource>(
      () => _i702.WorshipPlanRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i372.WorshipSongsRemoteDataSource>(
      () => _i372.WorshipSongsRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i115.WorshipTemplatesRemoteDataSource>(
      () => _i115.WorshipTemplatesRemoteDataSource(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i1066.WorshipAccessRepository>(
      () => _i781.WorshipAccessRepositoryImpl(gh<_i304.WorshipApi>()),
    );
    gh.lazySingleton<_i550.GetWordSearchMapUseCase>(
      () => _i550.GetWordSearchMapUseCase(gh<_i36.WordSearchRepository>()),
    );
    gh.lazySingleton<_i550.GetWordSearchWorldUseCase>(
      () => _i550.GetWordSearchWorldUseCase(gh<_i36.WordSearchRepository>()),
    );
    gh.lazySingleton<_i550.StartWordSearchLevelUseCase>(
      () => _i550.StartWordSearchLevelUseCase(gh<_i36.WordSearchRepository>()),
    );
    gh.lazySingleton<_i550.GetWordSearchHintUseCase>(
      () => _i550.GetWordSearchHintUseCase(gh<_i36.WordSearchRepository>()),
    );
    gh.lazySingleton<_i550.CompleteWordSearchLevelUseCase>(
      () =>
          _i550.CompleteWordSearchLevelUseCase(gh<_i36.WordSearchRepository>()),
    );
    gh.lazySingleton<_i550.GetWordSearchLeaderboardUseCase>(
      () => _i550.GetWordSearchLeaderboardUseCase(
        gh<_i36.WordSearchRepository>(),
      ),
    );
    gh.lazySingleton<_i550.SetWordSearchRankingVisibilityUseCase>(
      () => _i550.SetWordSearchRankingVisibilityUseCase(
        gh<_i36.WordSearchRepository>(),
      ),
    );
    gh.lazySingleton<_i180.NewsEngagementRepository>(
      () => _i851.NewsEngagementRepositoryImpl(
        gh<_i148.NewsEngagementRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i539.AppConfigRepository>(
      () => _i488.AppConfigRepositoryImpl(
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
    gh.lazySingleton<_i1012.FriendChallengeRepository>(
      () => _i635.FriendChallengeRepositoryImpl(
        gh<_i553.FriendChallengeRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i136.PastoralVisitRepository>(
      () => _i595.PastoralVisitRepositoryImpl(
        gh<_i547.PastoralVisitRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i317.DeleteNewsCommentUseCase>(
      () =>
          _i317.DeleteNewsCommentUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i535.GetNewsCommentsUseCase>(
      () => _i535.GetNewsCommentsUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i573.PostNewsCommentUseCase>(
      () => _i573.PostNewsCommentUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i197.SetNewsCommentLikedUseCase>(
      () => _i197.SetNewsCommentLikedUseCase(
        gh<_i180.NewsEngagementRepository>(),
      ),
    );
    gh.lazySingleton<_i351.SetNewsLikedUseCase>(
      () => _i351.SetNewsLikedUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i981.SetNewsSavedUseCase>(
      () => _i981.SetNewsSavedUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i110.ShareNewsUseCase>(
      () => _i110.ShareNewsUseCase(gh<_i180.NewsEngagementRepository>()),
    );
    gh.lazySingleton<_i207.MyVolunteerEnrollmentsProvider>(
      () => _i207.MyVolunteerEnrollmentsProvider(
        gh<_i19.GetVolunteerEnrollmentsPagedUseCase>(),
        gh<_i15.CancelVolunteerEnrollmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i689.DeleteLessonCommentUseCase>(
      () =>
          _i689.DeleteLessonCommentUseCase(gh<_i758.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i574.GetLessonCommentsUseCase>(
      () => _i574.GetLessonCommentsUseCase(gh<_i758.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i422.PostLessonCommentUseCase>(
      () => _i422.PostLessonCommentUseCase(gh<_i758.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i128.ResolveLessonCommentUseCase>(
      () => _i128.ResolveLessonCommentUseCase(
        gh<_i758.LessonCommentRepository>(),
      ),
    );
    gh.lazySingleton<_i167.UpdateLessonCommentUseCase>(
      () =>
          _i167.UpdateLessonCommentUseCase(gh<_i758.LessonCommentRepository>()),
    );
    gh.lazySingleton<_i315.WordSearchMapProvider>(
      () => _i315.WordSearchMapProvider(
        gh<_i550.GetWordSearchMapUseCase>(),
        gh<_i550.GetWordSearchWorldUseCase>(),
      ),
    );
    gh.lazySingleton<_i160.AppConfigProvider>(
      () => _i160.AppConfigProvider(gh<_i457.GetAppConfigUseCase>()),
    );
    gh.lazySingleton<_i335.ArchivePrayerRequestUseCase>(
      () => _i335.ArchivePrayerRequestUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i31.GetPrayQueueUseCase>(
      () => _i31.GetPrayQueueUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i1070.GetPrayerEncouragementsUseCase>(
      () => _i1070.GetPrayerEncouragementsUseCase(
        gh<_i952.PrayerWallRepository>(),
      ),
    );
    gh.lazySingleton<_i766.GetPrayerUpdatesUseCase>(
      () => _i766.GetPrayerUpdatesUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i161.GetPrayerWallSettingsUseCase>(
      () =>
          _i161.GetPrayerWallSettingsUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i782.PostPrayerEncouragementUseCase>(
      () => _i782.PostPrayerEncouragementUseCase(
        gh<_i952.PrayerWallRepository>(),
      ),
    );
    gh.lazySingleton<_i642.PostPrayerUpdateUseCase>(
      () => _i642.PostPrayerUpdateUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i505.RenewPrayerRequestUseCase>(
      () => _i505.RenewPrayerRequestUseCase(gh<_i952.PrayerWallRepository>()),
    );
    gh.lazySingleton<_i84.GetVolunteeringConfigUseCase>(
      () => _i84.GetVolunteeringConfigUseCase(
        gh<_i261.VolunteeringConfigRepository>(),
      ),
    );
    gh.lazySingleton<_i127.CancelEventOrderUseCase>(
      () => _i127.CancelEventOrderUseCase(gh<_i487.EventStoreRepository>()),
    );
    gh.lazySingleton<_i54.CreateEventOrderUseCase>(
      () => _i54.CreateEventOrderUseCase(gh<_i487.EventStoreRepository>()),
    );
    gh.lazySingleton<_i611.GetEventStoreUseCase>(
      () => _i611.GetEventStoreUseCase(gh<_i487.EventStoreRepository>()),
    );
    gh.lazySingleton<_i137.GetMemberPurchasesUseCase>(
      () => _i137.GetMemberPurchasesUseCase(gh<_i487.EventStoreRepository>()),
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
    gh.lazySingleton<_i378.DailyVerseVideoUploader>(
      () => _i378.DailyVerseVideoUploader(
        gh<_i519.Client>(),
        gh<_i729.DailyVerseContentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i51.NewsEngagementProvider>(
      () => _i51.NewsEngagementProvider(
        gh<_i351.SetNewsLikedUseCase>(),
        gh<_i981.SetNewsSavedUseCase>(),
        gh<_i110.ShareNewsUseCase>(),
      ),
    );
    gh.lazySingleton<_i238.GetNewsDetailUseCase>(
      () => _i238.GetNewsDetailUseCase(gh<_i1039.NewsRepository>()),
    );
    gh.lazySingleton<_i502.GetNewsPagedUseCase>(
      () => _i502.GetNewsPagedUseCase(gh<_i1039.NewsRepository>()),
    );
    gh.lazySingleton<_i728.RegisterMemberUseCase>(
      () => _i728.RegisterMemberUseCase(gh<_i210.MemberRepository>()),
    );
    gh.lazySingleton<_i425.DailyVerseEngagementRepository>(
      () => _i274.DailyVerseEngagementRepositoryImpl(
        gh<_i150.DailyVerseEngagementRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i370.CourseAssessmentRepository>(
      () => _i192.CourseAssessmentRepositoryImpl(
        gh<_i163.CourseAssessmentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i28.WorshipChatRepository>(
      () => _i919.WorshipChatRepositoryImpl(
        gh<_i313.WorshipChatRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i258.PushNotificationRepository>(
      () => _i909.PushNotificationRepositoryImpl(
        gh<_i259.PushNotificationRemoteDataSource>(),
      ),
    );
    gh.factory<_i486.NewsCommentsProvider>(
      () => _i486.NewsCommentsProvider(
        gh<_i535.GetNewsCommentsUseCase>(),
        gh<_i573.PostNewsCommentUseCase>(),
        gh<_i317.DeleteNewsCommentUseCase>(),
        gh<_i197.SetNewsCommentLikedUseCase>(),
      ),
    );
    gh.lazySingleton<_i266.GetDailyChallengeBadgesUseCase>(
      () => _i266.GetDailyChallengeBadgesUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i407.GetDailyChallengeGroupsUseCase>(
      () => _i407.GetDailyChallengeGroupsUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i949.GetDailyChallengeHistoryUseCase>(
      () => _i949.GetDailyChallengeHistoryUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i65.GetDailyChallengeLeagueUseCase>(
      () => _i65.GetDailyChallengeLeagueUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i863.GetDailyChallengeMissionsUseCase>(
      () => _i863.GetDailyChallengeMissionsUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i459.GetDailyChallengeProgressUseCase>(
      () => _i459.GetDailyChallengeProgressUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i777.GetDailyChallengeQuestionUseCase>(
      () => _i777.GetDailyChallengeQuestionUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i700.GetDailyChallengeRankingUseCase>(
      () => _i700.GetDailyChallengeRankingUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i700.SetDailyChallengeRankingVisibilityUseCase>(
      () => _i700.SetDailyChallengeRankingVisibilityUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i416.GetDailyChallengeStatsUseCase>(
      () => _i416.GetDailyChallengeStatsUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i651.GetDailyChallengeStreakUseCase>(
      () => _i651.GetDailyChallengeStreakUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i216.GetDailyChallengeTodayUseCase>(
      () => _i216.GetDailyChallengeTodayUseCase(
        gh<_i383.DailyChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i320.SubmitDailyChallengeAnswerUseCase>(
      () => _i320.SubmitDailyChallengeAnswerUseCase(
        gh<_i383.DailyChallengeRepository>(),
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
    gh.lazySingleton<_i50.TeamChannelRepository>(
      () => _i967.TeamChannelRepositoryImpl(
        gh<_i838.TeamChannelRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i811.ChatRealtimeRemoteDataSource>(
      () => _i811.ChatRealtimeRemoteDataSource(
        gh<_i304.WorshipApi>(),
        gh<_i566.MemberChatRemoteDataSource>(),
        gh<_i498.PusherSocket>(),
      ),
    );
    gh.lazySingleton<_i962.CreatePrayerRequestUseCase>(
      () =>
          _i962.CreatePrayerRequestUseCase(gh<_i377.PrayerRequestRepository>()),
    );
    gh.lazySingleton<_i575.GetPrayerRequestsUseCase>(
      () => _i575.GetPrayerRequestsUseCase(gh<_i377.PrayerRequestRepository>()),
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
    gh.lazySingleton<_i440.DailyChallengeCompetitionRepository>(
      () => _i839.DailyChallengeCompetitionRepositoryImpl(
        gh<_i495.DailyChallengeCompetitionRemoteDataSource>(),
      ),
    );
    gh.factory<_i485.WordSearchRankingProvider>(
      () => _i485.WordSearchRankingProvider(
        gh<_i550.GetWordSearchLeaderboardUseCase>(),
        gh<_i550.SetWordSearchRankingVisibilityUseCase>(),
        gh<_i458.WordSearchRankingCache>(),
      ),
    );
    gh.lazySingleton<_i1058.MemberSettingsRepository>(
      () => _i1033.MemberSettingsRepositoryImpl(
        gh<_i751.MemberSettingsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i997.ChatPollsRepository>(
      () =>
          _i245.ChatPollsRepositoryImpl(gh<_i898.ChatPollsRemoteDataSource>()),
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
    gh.lazySingleton<_i249.DeleteWorshipChatMessageUseCase>(
      () => _i249.DeleteWorshipChatMessageUseCase(
        gh<_i28.WorshipChatRepository>(),
      ),
    );
    gh.lazySingleton<_i162.DeleteWorshipChatUseCase>(
      () => _i162.DeleteWorshipChatUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i385.EditWorshipChatMessageUseCase>(
      () =>
          _i385.EditWorshipChatMessageUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i815.GetWorshipChatMessagesUseCase>(
      () =>
          _i815.GetWorshipChatMessagesUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i230.GetWorshipChatsUseCase>(
      () => _i230.GetWorshipChatsUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i503.MarkWorshipChatReadUseCase>(
      () => _i503.MarkWorshipChatReadUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i687.OpenWorshipChatSubjectUseCase>(
      () =>
          _i687.OpenWorshipChatSubjectUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i637.ReactToWorshipChatMessageUseCase>(
      () => _i637.ReactToWorshipChatMessageUseCase(
        gh<_i28.WorshipChatRepository>(),
      ),
    );
    gh.lazySingleton<_i9.SendWorshipChatMessageUseCase>(
      () => _i9.SendWorshipChatMessageUseCase(gh<_i28.WorshipChatRepository>()),
    );
    gh.lazySingleton<_i896.GetAssessmentResultUseCase>(
      () => _i896.GetAssessmentResultUseCase(
        gh<_i370.CourseAssessmentRepository>(),
      ),
    );
    gh.lazySingleton<_i812.StartAssessmentAttemptUseCase>(
      () => _i812.StartAssessmentAttemptUseCase(
        gh<_i370.CourseAssessmentRepository>(),
      ),
    );
    gh.lazySingleton<_i743.SubmitAssessmentAttemptUseCase>(
      () => _i743.SubmitAssessmentAttemptUseCase(
        gh<_i370.CourseAssessmentRepository>(),
      ),
    );
    gh.lazySingleton<_i867.AutoCheckInAttendanceUseCase>(
      () =>
          _i867.AutoCheckInAttendanceUseCase(gh<_i614.AttendanceRepository>()),
    );
    gh.lazySingleton<_i431.CreateAttendanceUseCase>(
      () => _i431.CreateAttendanceUseCase(gh<_i614.AttendanceRepository>()),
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
    gh.lazySingleton<_i567.GetAutoAttendanceContextUseCase>(
      () => _i567.GetAutoAttendanceContextUseCase(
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
    gh.lazySingleton<_i189.KidsCheckinRepository>(
      () => _i306.KidsCheckinRepositoryImpl(
        gh<_i312.KidsCheckinRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i126.MemberAvatarRepository>(
      () => _i571.MemberAvatarRepositoryImpl(
        gh<_i726.MemberAvatarRemoteDataSource>(),
      ),
    );
    gh.factory<_i540.EventsProvider>(
      () => _i540.EventsProvider(gh<_i179.EventApiService>()),
    );
    gh.factory<_i465.MyEventRegistrationsProvider>(
      () => _i465.MyEventRegistrationsProvider(gh<_i179.EventApiService>()),
    );
    gh.factory<_i1040.WordSearchGameProvider>(
      () => _i1040.WordSearchGameProvider(
        gh<_i550.StartWordSearchLevelUseCase>(),
        gh<_i550.GetWordSearchHintUseCase>(),
        gh<_i550.CompleteWordSearchLevelUseCase>(),
      ),
    );
    gh.lazySingleton<_i151.DailyChallengeProvider>(
      () => _i151.DailyChallengeProvider(
        gh<_i216.GetDailyChallengeTodayUseCase>(),
        gh<_i416.GetDailyChallengeStatsUseCase>(),
        gh<_i320.SubmitDailyChallengeAnswerUseCase>(),
      ),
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
    gh.lazySingleton<_i426.ShareDailyVerseUseCase>(
      () => _i426.ShareDailyVerseUseCase(
        gh<_i425.DailyVerseEngagementRepository>(),
      ),
    );
    gh.factory<_i875.MyDailyVersesProvider>(
      () => _i875.MyDailyVersesProvider(gh<_i227.GetMyDailyVersesUseCase>()),
    );
    gh.factory<_i797.AssessmentAttemptProvider>(
      () => _i797.AssessmentAttemptProvider(
        gh<_i812.StartAssessmentAttemptUseCase>(),
        gh<_i743.SubmitAssessmentAttemptUseCase>(),
        gh<_i896.GetAssessmentResultUseCase>(),
      ),
    );
    gh.lazySingleton<_i63.ChatRealtimeRepository>(
      () => _i860.ChatRealtimeRepositoryImpl(
        gh<_i811.ChatRealtimeRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i281.CancelAppointmentUseCase>(
      () => _i281.CancelAppointmentUseCase(gh<_i837.AppointmentRepository>()),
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
    gh.lazySingleton<_i423.DailyChallengeGameDetailsProvider>(
      () => _i423.DailyChallengeGameDetailsProvider(
        gh<_i651.GetDailyChallengeStreakUseCase>(),
        gh<_i863.GetDailyChallengeMissionsUseCase>(),
        gh<_i65.GetDailyChallengeLeagueUseCase>(),
        gh<_i266.GetDailyChallengeBadgesUseCase>(),
        gh<_i407.GetDailyChallengeGroupsUseCase>(),
      ),
    );
    gh.lazySingleton<_i129.AddFamilyMemberUseCase>(
      () => _i129.AddFamilyMemberUseCase(gh<_i1058.MemberSettingsRepository>()),
    );
    gh.lazySingleton<_i69.ConfirmMemberContactChangeUseCase>(
      () => _i69.ConfirmMemberContactChangeUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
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
    gh.lazySingleton<_i888.RequestMemberContactChangeUseCase>(
      () => _i888.RequestMemberContactChangeUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i1069.UpdateMemberPreferencesUseCase>(
      () => _i1069.UpdateMemberPreferencesUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i345.UpdateMemberProfileUseCase>(
      () => _i345.UpdateMemberProfileUseCase(
        gh<_i1058.MemberSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i456.GetFriendChallengesUseCase>(
      () => _i456.GetFriendChallengesUseCase(
        gh<_i1012.FriendChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i456.ManageFriendChallengeUseCase>(
      () => _i456.ManageFriendChallengeUseCase(
        gh<_i1012.FriendChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i456.FriendChallengeSocialUseCase>(
      () => _i456.FriendChallengeSocialUseCase(
        gh<_i1012.FriendChallengeRepository>(),
      ),
    );
    gh.lazySingleton<_i541.NewsLiveRepository>(
      () => _i770.NewsLiveRepositoryImpl(
        gh<_i811.ChatRealtimeRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i279.DailyVerseLiveRepository>(
      () => _i164.DailyVerseLiveRepositoryImpl(
        gh<_i811.ChatRealtimeRemoteDataSource>(),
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
        gh<_i281.CancelAppointmentUseCase>(),
        gh<_i29.RescheduleAppointmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i783.PrayerWallProvider>(
      () => _i783.PrayerWallProvider(
        gh<_i161.GetPrayerWallSettingsUseCase>(),
        gh<_i31.GetPrayQueueUseCase>(),
      ),
    );
    gh.lazySingleton<_i35.WorshipAgendaRepository>(
      () => _i112.WorshipAgendaRepositoryImpl(
        gh<_i45.WorshipAgendaRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i920.SendChatTypingUseCase>(
      () => _i920.SendChatTypingUseCase(gh<_i63.ChatRealtimeRepository>()),
    );
    gh.lazySingleton<_i891.WatchChatConversationUseCase>(
      () =>
          _i891.WatchChatConversationUseCase(gh<_i63.ChatRealtimeRepository>()),
    );
    gh.lazySingleton<_i1013.WatchChatInboxUseCase>(
      () => _i1013.WatchChatInboxUseCase(gh<_i63.ChatRealtimeRepository>()),
    );
    gh.lazySingleton<_i119.WatchMemberOnlineUseCase>(
      () => _i119.WatchMemberOnlineUseCase(gh<_i63.ChatRealtimeRepository>()),
    );
    gh.lazySingleton<_i16.WorshipTemplatesRepository>(
      () => _i730.WorshipTemplatesRepositoryImpl(
        gh<_i115.WorshipTemplatesRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i330.PastoralVisitsProvider>(
      () => _i330.PastoralVisitsProvider(
        gh<_i74.GetPastoralVisitsUseCase>(),
        gh<_i928.CreatePastoralVisitUseCase>(),
      ),
    );
    gh.lazySingleton<_i972.MemberOnlinePresence>(
      () => _i972.MemberOnlinePresence(gh<_i119.WatchMemberOnlineUseCase>()),
    );
    gh.lazySingleton<_i166.MemberSettingsProvider>(
      () => _i166.MemberSettingsProvider(
        gh<_i44.GetMemberFullProfileUseCase>(),
        gh<_i345.UpdateMemberProfileUseCase>(),
        gh<_i1069.UpdateMemberPreferencesUseCase>(),
        gh<_i129.AddFamilyMemberUseCase>(),
        gh<_i944.RemoveFamilyMemberUseCase>(),
        gh<_i888.RequestMemberContactChangeUseCase>(),
        gh<_i69.ConfirmMemberContactChangeUseCase>(),
      ),
    );
    gh.lazySingleton<_i40.GetWorshipAccessUseCase>(
      () => _i40.GetWorshipAccessUseCase(gh<_i1066.WorshipAccessRepository>()),
    );
    gh.lazySingleton<_i868.PrayerRequestsProvider>(
      () => _i868.PrayerRequestsProvider(
        gh<_i575.GetPrayerRequestsUseCase>(),
        gh<_i962.CreatePrayerRequestUseCase>(),
        gh<_i935.TogglePrayUseCase>(),
        gh<_i170.MarkPrayerAnsweredUseCase>(),
        gh<_i505.RenewPrayerRequestUseCase>(),
        gh<_i335.ArchivePrayerRequestUseCase>(),
      ),
    );
    gh.lazySingleton<_i453.CreateWorshipUnavailabilityUseCase>(
      () => _i453.CreateWorshipUnavailabilityUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i41.DeleteWorshipUnavailabilityUseCase>(
      () => _i41.DeleteWorshipUnavailabilityUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i557.GetNextWorshipServiceUseCase>(
      () => _i557.GetNextWorshipServiceUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i857.GetWorshipAssignmentsUseCase>(
      () => _i857.GetWorshipAssignmentsUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i398.GetWorshipUnavailabilitiesUseCase>(
      () => _i398.GetWorshipUnavailabilitiesUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i823.RespondWorshipAssignmentUseCase>(
      () => _i823.RespondWorshipAssignmentUseCase(
        gh<_i35.WorshipAgendaRepository>(),
      ),
    );
    gh.lazySingleton<_i1001.VolunteerOpportunitiesProvider>(
      () => _i1001.VolunteerOpportunitiesProvider(
        gh<_i628.GetVolunteerOpportunitiesPagedUseCase>(),
      ),
    );
    gh.factory<_i336.PrayerDetailProvider>(
      () => _i336.PrayerDetailProvider(
        gh<_i766.GetPrayerUpdatesUseCase>(),
        gh<_i1070.GetPrayerEncouragementsUseCase>(),
        gh<_i642.PostPrayerUpdateUseCase>(),
        gh<_i782.PostPrayerEncouragementUseCase>(),
      ),
    );
    gh.factory<_i604.RegistrationProvider>(
      () => _i604.RegistrationProvider(gh<_i728.RegisterMemberUseCase>()),
    );
    gh.lazySingleton<_i392.ChatExtrasRepository>(
      () =>
          _i76.ChatExtrasRepositoryImpl(gh<_i903.ChatExtrasRemoteDataSource>()),
    );
    gh.lazySingleton<_i228.ChatPollsUseCase>(
      () => _i228.ChatPollsUseCase(gh<_i997.ChatPollsRepository>()),
    );
    gh.lazySingleton<_i706.AddKidPickupPersonUseCase>(
      () => _i706.AddKidPickupPersonUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i168.AddKidUseCase>(
      () => _i168.AddKidUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i46.GetActiveKidsCheckinsUseCase>(
      () =>
          _i46.GetActiveKidsCheckinsUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i613.GetKidPickupPeopleUseCase>(
      () => _i613.GetKidPickupPeopleUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i756.GetKidsFamilyUseCase>(
      () => _i756.GetKidsFamilyUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i861.GetKidsServicesUseCase>(
      () => _i861.GetKidsServicesUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i816.PreCheckinKidsUseCase>(
      () => _i816.PreCheckinKidsUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i655.RemoveKidPickupPersonUseCase>(
      () =>
          _i655.RemoveKidPickupPersonUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i663.RespondKidAlertUseCase>(
      () => _i663.RespondKidAlertUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i824.UpdateKidCareUseCase>(
      () => _i824.UpdateKidCareUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i389.UpdateKidPickupPhotoUseCase>(
      () =>
          _i389.UpdateKidPickupPhotoUseCase(gh<_i189.KidsCheckinRepository>()),
    );
    gh.lazySingleton<_i229.GetCurrentUserUseCase>(
      () => _i229.GetCurrentUserUseCase(gh<_i8.AuthRepository>()),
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
    gh.lazySingleton<_i444.WorshipPlanRepository>(
      () => _i558.WorshipPlanRepositoryImpl(
        gh<_i702.WorshipPlanRemoteDataSource>(),
      ),
    );
    gh.factory<_i47.NewsDetailProvider>(
      () => _i47.NewsDetailProvider(gh<_i238.GetNewsDetailUseCase>()),
    );
    gh.factory<_i1027.LessonDiscussionProvider>(
      () => _i1027.LessonDiscussionProvider(
        gh<_i574.GetLessonCommentsUseCase>(),
        gh<_i422.PostLessonCommentUseCase>(),
        gh<_i167.UpdateLessonCommentUseCase>(),
        gh<_i689.DeleteLessonCommentUseCase>(),
        gh<_i128.ResolveLessonCommentUseCase>(),
      ),
    );
    gh.lazySingleton<_i854.WorshipSongsRepository>(
      () => _i263.WorshipSongsRepositoryImpl(
        gh<_i372.WorshipSongsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i393.ChangeChatPhotoUseCase>(
      () => _i393.ChangeChatPhotoUseCase(gh<_i392.ChatExtrasRepository>()),
    );
    gh.lazySingleton<_i664.GetChatMemberProfileUseCase>(
      () => _i664.GetChatMemberProfileUseCase(gh<_i392.ChatExtrasRepository>()),
    );
    gh.lazySingleton<_i291.GetChatStickersUseCase>(
      () => _i291.GetChatStickersUseCase(gh<_i392.ChatExtrasRepository>()),
    );
    gh.lazySingleton<_i94.DailyChallengeGameProvider>(
      () => _i94.DailyChallengeGameProvider(
        gh<_i459.GetDailyChallengeProgressUseCase>(),
      ),
    );
    gh.lazySingleton<_i490.WatchNewsUseCase>(
      () => _i490.WatchNewsUseCase(gh<_i541.NewsLiveRepository>()),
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
    gh.lazySingleton<_i813.DeleteWorshipPlanUseCase>(
      () => _i813.DeleteWorshipPlanUseCase(gh<_i444.WorshipPlanRepository>()),
    );
    gh.lazySingleton<_i761.GetWorshipPlanUseCase>(
      () => _i761.GetWorshipPlanUseCase(gh<_i444.WorshipPlanRepository>()),
    );
    gh.lazySingleton<_i521.PublishWorshipPlanUseCase>(
      () => _i521.PublishWorshipPlanUseCase(gh<_i444.WorshipPlanRepository>()),
    );
    gh.lazySingleton<_i511.SaveWorshipSetlistUseCase>(
      () => _i511.SaveWorshipSetlistUseCase(gh<_i444.WorshipPlanRepository>()),
    );
    gh.lazySingleton<_i1024.SearchWorshipSongsUseCase>(
      () => _i1024.SearchWorshipSongsUseCase(gh<_i444.WorshipPlanRepository>()),
    );
    gh.lazySingleton<_i190.WorshipOrganizeRepository>(
      () => _i532.WorshipOrganizeRepositoryImpl(
        gh<_i971.WorshipOrganizeRemoteDataSource>(),
      ),
    );
    gh.factory<_i373.WorshipConversationProvider>(
      () => _i373.WorshipConversationProvider(
        gh<_i815.GetWorshipChatMessagesUseCase>(),
        gh<_i9.SendWorshipChatMessageUseCase>(),
        gh<_i503.MarkWorshipChatReadUseCase>(),
        gh<_i249.DeleteWorshipChatMessageUseCase>(),
        gh<_i891.WatchChatConversationUseCase>(),
        gh<_i920.SendChatTypingUseCase>(),
        gh<_i385.EditWorshipChatMessageUseCase>(),
        gh<_i637.ReactToWorshipChatMessageUseCase>(),
        gh<_i228.ChatPollsUseCase>(),
      ),
    );
    gh.lazySingleton<_i731.MemberChatRepository>(
      () => _i792.MemberChatRepositoryImpl(
        gh<_i566.MemberChatRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i916.VolunteeringConfigProvider>(
      () => _i916.VolunteeringConfigProvider(
        gh<_i84.GetVolunteeringConfigUseCase>(),
      ),
    );
    gh.lazySingleton<_i186.WorshipAgendaProvider>(
      () => _i186.WorshipAgendaProvider(
        gh<_i857.GetWorshipAssignmentsUseCase>(),
        gh<_i823.RespondWorshipAssignmentUseCase>(),
      ),
    );
    gh.lazySingleton<_i893.DailyChallengeExtrasProvider>(
      () => _i893.DailyChallengeExtrasProvider(
        gh<_i700.GetDailyChallengeRankingUseCase>(),
        gh<_i700.SetDailyChallengeRankingVisibilityUseCase>(),
        gh<_i949.GetDailyChallengeHistoryUseCase>(),
        gh<_i777.GetDailyChallengeQuestionUseCase>(),
      ),
    );
    gh.lazySingleton<_i937.SermonsProvider>(
      () => _i937.SermonsProvider(
        gh<_i910.GetSermonSeriesUseCase>(),
        gh<_i319.GetSermonsUseCase>(),
        gh<_i923.GetSermonDetailUseCase>(),
      ),
    );
    gh.factory<_i631.EventStoreProvider>(
      () => _i631.EventStoreProvider(
        gh<_i611.GetEventStoreUseCase>(),
        gh<_i54.CreateEventOrderUseCase>(),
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
    gh.lazySingleton<_i665.DigitalCardProvider>(
      () => _i665.DigitalCardProvider(gh<_i463.GetDigitalCardUseCase>()),
    );
    gh.lazySingleton<_i590.RegisterDeviceTokenUseCase>(
      () => _i590.RegisterDeviceTokenUseCase(
        gh<_i258.PushNotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i412.UnregisterDeviceTokenUseCase>(
      () => _i412.UnregisterDeviceTokenUseCase(
        gh<_i258.PushNotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i285.GetChallengeCompetitionUseCase>(
      () => _i285.GetChallengeCompetitionUseCase(
        gh<_i440.DailyChallengeCompetitionRepository>(),
      ),
    );
    gh.lazySingleton<_i285.ApplyToChallengeCompetitionUseCase>(
      () => _i285.ApplyToChallengeCompetitionUseCase(
        gh<_i440.DailyChallengeCompetitionRepository>(),
      ),
    );
    gh.lazySingleton<_i285.VoteInChallengeCompetitionUseCase>(
      () => _i285.VoteInChallengeCompetitionUseCase(
        gh<_i440.DailyChallengeCompetitionRepository>(),
      ),
    );
    gh.lazySingleton<_i285.ChallengeCompetitionRoundUseCase>(
      () => _i285.ChallengeCompetitionRoundUseCase(
        gh<_i440.DailyChallengeCompetitionRepository>(),
      ),
    );
    gh.lazySingleton<_i968.GetMemberBirthdaysUseCase>(
      () => _i968.GetMemberBirthdaysUseCase(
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
    gh.factory<_i1042.PrayNowProvider>(
      () => _i1042.PrayNowProvider(
        gh<_i31.GetPrayQueueUseCase>(),
        gh<_i935.TogglePrayUseCase>(),
      ),
    );
    gh.lazySingleton<_i835.WorshipChatsProvider>(
      () => _i835.WorshipChatsProvider(
        gh<_i230.GetWorshipChatsUseCase>(),
        gh<_i1013.WatchChatInboxUseCase>(),
        gh<_i162.DeleteWorshipChatUseCase>(),
      ),
    );
    gh.factory<_i379.WorshipSetlistEditorProvider>(
      () => _i379.WorshipSetlistEditorProvider(
        gh<_i511.SaveWorshipSetlistUseCase>(),
        gh<_i1024.SearchWorshipSongsUseCase>(),
      ),
    );
    gh.lazySingleton<_i873.AddTeamMembersUseCase>(
      () => _i873.AddTeamMembersUseCase(gh<_i50.TeamChannelRepository>()),
    );
    gh.lazySingleton<_i130.GetChannelPeopleUseCase>(
      () => _i130.GetChannelPeopleUseCase(gh<_i50.TeamChannelRepository>()),
    );
    gh.lazySingleton<_i346.GetTeamCandidatesUseCase>(
      () => _i346.GetTeamCandidatesUseCase(gh<_i50.TeamChannelRepository>()),
    );
    gh.lazySingleton<_i879.RemoveTeamMemberUseCase>(
      () => _i879.RemoveTeamMemberUseCase(gh<_i50.TeamChannelRepository>()),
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
    gh.lazySingleton<_i742.AddWorshipSongFileUseCase>(
      () => _i742.AddWorshipSongFileUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i592.ChangeWorshipSongKeyUseCase>(
      () =>
          _i592.ChangeWorshipSongKeyUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i17.CopyWorshipSongUseCase>(
      () => _i17.CopyWorshipSongUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i287.DeleteWorshipSongFileUseCase>(
      () => _i287.DeleteWorshipSongFileUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i827.DeleteWorshipSongFolderUseCase>(
      () => _i827.DeleteWorshipSongFolderUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i297.GetWorshipSongChartUseCase>(
      () =>
          _i297.GetWorshipSongChartUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i696.GetWorshipSongFacetsUseCase>(
      () =>
          _i696.GetWorshipSongFacetsUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i974.GetWorshipSongFilesUseCase>(
      () =>
          _i974.GetWorshipSongFilesUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i460.GetWorshipSongFoldersUseCase>(
      () => _i460.GetWorshipSongFoldersUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i1011.GetWorshipSongPreferencesUseCase>(
      () => _i1011.GetWorshipSongPreferencesUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i825.GetWorshipSongUseCase>(
      () => _i825.GetWorshipSongUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i638.GetWorshipSongsUseCase>(
      () => _i638.GetWorshipSongsUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i862.ImportWorshipSongsUseCase>(
      () => _i862.ImportWorshipSongsUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i282.RenameWorshipSongFileUseCase>(
      () => _i282.RenameWorshipSongFileUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i889.ResetWorshipSongPreferencesUseCase>(
      () => _i889.ResetWorshipSongPreferencesUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i113.SaveWorshipMemberPreferencesUseCase>(
      () => _i113.SaveWorshipMemberPreferencesUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i998.SaveWorshipSongFolderUseCase>(
      () => _i998.SaveWorshipSongFolderUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i840.SaveWorshipSongPreferencesUseCase>(
      () => _i840.SaveWorshipSongPreferencesUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.lazySingleton<_i500.SaveWorshipSongUseCase>(
      () => _i500.SaveWorshipSongUseCase(gh<_i854.WorshipSongsRepository>()),
    );
    gh.lazySingleton<_i62.SetWorshipSongFavoriteUseCase>(
      () => _i62.SetWorshipSongFavoriteUseCase(
        gh<_i854.WorshipSongsRepository>(),
      ),
    );
    gh.factory<_i580.PendingAttendanceProvider>(
      () => _i580.PendingAttendanceProvider(
        gh<_i333.GetPendingEventsUseCase>(),
        gh<_i940.GetPendingServicesUseCase>(),
        gh<_i431.CreateAttendanceUseCase>(),
      ),
    );
    gh.lazySingleton<_i1006.WorshipSongsProvider>(
      () => _i1006.WorshipSongsProvider(
        gh<_i638.GetWorshipSongsUseCase>(),
        gh<_i825.GetWorshipSongUseCase>(),
        gh<_i17.CopyWorshipSongUseCase>(),
        gh<_i500.SaveWorshipSongUseCase>(),
        gh<_i696.GetWorshipSongFacetsUseCase>(),
        gh<_i62.SetWorshipSongFavoriteUseCase>(),
        gh<_i460.GetWorshipSongFoldersUseCase>(),
        gh<_i998.SaveWorshipSongFolderUseCase>(),
        gh<_i827.DeleteWorshipSongFolderUseCase>(),
        gh<_i862.ImportWorshipSongsUseCase>(),
      ),
    );
    gh.lazySingleton<_i1052.PushNotificationService>(
      () => _i1052.PushNotificationService(
        gh<_i590.RegisterDeviceTokenUseCase>(),
        gh<_i412.UnregisterDeviceTokenUseCase>(),
      ),
    );
    gh.factory<_i645.MemberPurchasesProvider>(
      () => _i645.MemberPurchasesProvider(
        gh<_i137.GetMemberPurchasesUseCase>(),
        gh<_i127.CancelEventOrderUseCase>(),
      ),
    );
    gh.lazySingleton<_i1023.AutoAttendanceProvider>(
      () => _i1023.AutoAttendanceProvider(
        gh<_i567.GetAutoAttendanceContextUseCase>(),
        gh<_i867.AutoCheckInAttendanceUseCase>(),
        gh<_i362.MyAttendancesProvider>(),
        gh<_i1052.PushNotificationService>(),
        gh<_i519.Client>(),
      ),
    );
    gh.lazySingleton<_i283.WatchDailyVerseUseCase>(
      () => _i283.WatchDailyVerseUseCase(gh<_i279.DailyVerseLiveRepository>()),
    );
    gh.lazySingleton<_i213.NewsProvider>(
      () => _i213.NewsProvider(gh<_i502.GetNewsPagedUseCase>()),
    );
    gh.lazySingleton<_i563.DailyVerseRepository>(
      () => _i152.DailyVerseRepositoryImpl(
        gh<_i178.DailyVerseRemoteDataSource>(),
        gh<_i729.DailyVerseContentRemoteDataSource>(),
        gh<_i378.DailyVerseVideoUploader>(),
        gh<_i280.DailyVerseTodayCache>(),
      ),
    );
    gh.lazySingleton<_i1002.WorshipNextServiceProvider>(
      () => _i1002.WorshipNextServiceProvider(
        gh<_i557.GetNextWorshipServiceUseCase>(),
      ),
    );
    gh.lazySingleton<_i169.CompleteCourseLessonUseCase>(
      () => _i169.CompleteCourseLessonUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i817.EnrollCourseUseCase>(
      () => _i817.EnrollCourseUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i994.GetCourseCertificateUseCase>(
      () => _i994.GetCourseCertificateUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i48.GetCourseDetailUseCase>(
      () => _i48.GetCourseDetailUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i577.GetCoursesUseCase>(
      () => _i577.GetCoursesUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i246.GetMyCourseEnrollmentsUseCase>(
      () => _i246.GetMyCourseEnrollmentsUseCase(gh<_i872.CourseRepository>()),
    );
    gh.lazySingleton<_i732.MemberBirthdayProvider>(
      () =>
          _i732.MemberBirthdayProvider(gh<_i44.GetMemberFullProfileUseCase>()),
    );
    gh.lazySingleton<_i506.RecordCourseLessonVideoViewUseCase>(
      () => _i506.RecordCourseLessonVideoViewUseCase(
        gh<_i872.CourseRepository>(),
      ),
    );
    gh.lazySingleton<_i193.ReadingPlansProvider>(
      () => _i193.ReadingPlansProvider(
        gh<_i172.GetReadingPlansUseCase>(),
        gh<_i973.GetReadingPlanDetailUseCase>(),
        gh<_i548.StartReadingPlanUseCase>(),
        gh<_i347.CompleteReadingPlanDayUseCase>(),
      ),
    );
    gh.factory<_i774.WorshipSongFilesProvider>(
      () => _i774.WorshipSongFilesProvider(
        gh<_i974.GetWorshipSongFilesUseCase>(),
        gh<_i742.AddWorshipSongFileUseCase>(),
        gh<_i282.RenameWorshipSongFileUseCase>(),
        gh<_i287.DeleteWorshipSongFileUseCase>(),
      ),
    );
    gh.factory<_i666.DailyVerseCommentsProvider>(
      () => _i666.DailyVerseCommentsProvider(
        gh<_i476.GetDailyVerseCommentsUseCase>(),
        gh<_i809.AddDailyVerseCommentUseCase>(),
        gh<_i773.DeleteDailyVerseCommentUseCase>(),
      ),
    );
    gh.lazySingleton<_i277.ChooseAvatarInitialsUseCase>(
      () => _i277.ChooseAvatarInitialsUseCase(
        gh<_i126.MemberAvatarRepository>(),
        gh<_i198.MemberAvatarCache>(),
      ),
    );
    gh.lazySingleton<_i794.ChooseAvatarPresetUseCase>(
      () => _i794.ChooseAvatarPresetUseCase(
        gh<_i126.MemberAvatarRepository>(),
        gh<_i198.MemberAvatarCache>(),
      ),
    );
    gh.lazySingleton<_i597.GetAvatarPresetsUseCase>(
      () => _i597.GetAvatarPresetsUseCase(
        gh<_i126.MemberAvatarRepository>(),
        gh<_i198.MemberAvatarCache>(),
      ),
    );
    gh.lazySingleton<_i894.RemoveMemberAvatarUseCase>(
      () => _i894.RemoveMemberAvatarUseCase(
        gh<_i126.MemberAvatarRepository>(),
        gh<_i198.MemberAvatarCache>(),
      ),
    );
    gh.lazySingleton<_i21.UploadAvatarPhotoUseCase>(
      () => _i21.UploadAvatarPhotoUseCase(
        gh<_i126.MemberAvatarRepository>(),
        gh<_i198.MemberAvatarCache>(),
      ),
    );
    gh.lazySingleton<_i97.MyAppointmentsProvider>(
      () =>
          _i97.MyAppointmentsProvider(gh<_i615.GetAppointmentsPagedUseCase>()),
    );
    gh.lazySingleton<_i561.WorshipUnavailabilityProvider>(
      () => _i561.WorshipUnavailabilityProvider(
        gh<_i398.GetWorshipUnavailabilitiesUseCase>(),
        gh<_i453.CreateWorshipUnavailabilityUseCase>(),
        gh<_i41.DeleteWorshipUnavailabilityUseCase>(),
      ),
    );
    gh.lazySingleton<_i596.FriendChallengeProvider>(
      () => _i596.FriendChallengeProvider(
        gh<_i456.GetFriendChallengesUseCase>(),
        gh<_i456.ManageFriendChallengeUseCase>(),
        gh<_i456.FriendChallengeSocialUseCase>(),
      ),
    );
    gh.lazySingleton<_i607.CreateTestimonyUseCase>(
      () => _i607.CreateTestimonyUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i286.EncourageTestimonyUseCase>(
      () => _i286.EncourageTestimonyUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i653.GetTestimoniesUseCase>(
      () => _i653.GetTestimoniesUseCase(gh<_i501.TestimonyRepository>()),
    );
    gh.lazySingleton<_i371.DailyChallengeCompetitionProvider>(
      () => _i371.DailyChallengeCompetitionProvider(
        gh<_i285.GetChallengeCompetitionUseCase>(),
        gh<_i285.ApplyToChallengeCompetitionUseCase>(),
        gh<_i285.VoteInChallengeCompetitionUseCase>(),
        gh<_i285.ChallengeCompetitionRoundUseCase>(),
      ),
    );
    gh.factory<_i7.DailyVerseEngagementProvider>(
      () => _i7.DailyVerseEngagementProvider(
        gh<_i284.SetDailyVerseReactionUseCase>(),
        gh<_i892.GetDailyVerseEngagementUseCase>(),
        gh<_i283.WatchDailyVerseUseCase>(),
      ),
    );
    gh.lazySingleton<_i1071.CreatePlanFromTemplateUseCase>(
      () => _i1071.CreatePlanFromTemplateUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i965.DeleteWorshipReminderRuleUseCase>(
      () => _i965.DeleteWorshipReminderRuleUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i520.DeleteWorshipTemplateUseCase>(
      () => _i520.DeleteWorshipTemplateUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i808.ListTemplateGroupsUseCase>(
      () => _i808.ListTemplateGroupsUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i938.ListTemplatePositionsUseCase>(
      () => _i938.ListTemplatePositionsUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i775.ListTemplateSourcesUseCase>(
      () => _i775.ListTemplateSourcesUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i1043.ListWorshipReminderRulesUseCase>(
      () => _i1043.ListWorshipReminderRulesUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i241.ListWorshipTemplatesUseCase>(
      () => _i241.ListWorshipTemplatesUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i703.SaveWorshipReminderRuleUseCase>(
      () => _i703.SaveWorshipReminderRuleUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i581.SaveWorshipTemplateUseCase>(
      () => _i581.SaveWorshipTemplateUseCase(
        gh<_i16.WorshipTemplatesRepository>(),
      ),
    );
    gh.lazySingleton<_i643.AuthProvider>(
      () => _i643.AuthProvider(
        gh<_i303.LoginUseCase>(),
        gh<_i229.GetCurrentUserUseCase>(),
        gh<_i1055.LogoutUseCase>(),
        gh<_i316.Verify2FaUseCase>(),
      ),
    );
    gh.lazySingleton<_i427.ApproveSmallGroupMemberUseCase>(
      () => _i427.ApproveSmallGroupMemberUseCase(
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
    gh.lazySingleton<_i733.LeaveSmallGroupUseCase>(
      () => _i733.LeaveSmallGroupUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i80.RecordSmallGroupSessionUseCase>(
      () =>
          _i80.RecordSmallGroupSessionUseCase(gh<_i109.SmallGroupRepository>()),
    );
    gh.lazySingleton<_i116.DailyContentRefreshService>(
      () => _i116.DailyContentRefreshService(
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.lazySingleton<_i1041.NotificationNavigationService>(
      () => _i1041.NotificationNavigationService(
        gh<_i1052.PushNotificationService>(),
      ),
    );
    gh.lazySingleton<_i461.AddWorshipGroupUseCase>(
      () => _i461.AddWorshipGroupUseCase(gh<_i190.WorshipOrganizeRepository>()),
    );
    gh.lazySingleton<_i410.AddWorshipOrganizerUseCase>(
      () => _i410.AddWorshipOrganizerUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i464.AssignSchedulePersonUseCase>(
      () => _i464.AssignSchedulePersonUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i762.CreateSchedulePlanUseCase>(
      () => _i762.CreateSchedulePlanUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i433.DeleteWorshipPositionUseCase>(
      () => _i433.DeleteWorshipPositionUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i993.ListAvailableTeamsUseCase>(
      () => _i993.ListAvailableTeamsUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i886.ListPlanAvailabilityUseCase>(
      () => _i886.ListPlanAvailabilityUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i49.ListPlanSourcesUseCase>(
      () => _i49.ListPlanSourcesUseCase(gh<_i190.WorshipOrganizeRepository>()),
    );
    gh.lazySingleton<_i338.ListSchedulePlansUseCase>(
      () =>
          _i338.ListSchedulePlansUseCase(gh<_i190.WorshipOrganizeRepository>()),
    );
    gh.lazySingleton<_i864.ListWorshipGroupsUseCase>(
      () =>
          _i864.ListWorshipGroupsUseCase(gh<_i190.WorshipOrganizeRepository>()),
    );
    gh.lazySingleton<_i66.ListWorshipOrganizersUseCase>(
      () => _i66.ListWorshipOrganizersUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i662.ListWorshipPositionsUseCase>(
      () => _i662.ListWorshipPositionsUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i439.LoadSchedulePlanUseCase>(
      () =>
          _i439.LoadSchedulePlanUseCase(gh<_i190.WorshipOrganizeRepository>()),
    );
    gh.lazySingleton<_i720.PublishSchedulePlanUseCase>(
      () => _i720.PublishSchedulePlanUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i747.RemoveSchedulePersonUseCase>(
      () => _i747.RemoveSchedulePersonUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i187.RemoveWorshipGroupUseCase>(
      () => _i187.RemoveWorshipGroupUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i514.RemoveWorshipOrganizerUseCase>(
      () => _i514.RemoveWorshipOrganizerUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i10.SaveWorshipPositionUseCase>(
      () => _i10.SaveWorshipPositionUseCase(
        gh<_i190.WorshipOrganizeRepository>(),
      ),
    );
    gh.lazySingleton<_i646.WorshipAccessProvider>(
      () => _i646.WorshipAccessProvider(gh<_i40.GetWorshipAccessUseCase>()),
    );
    gh.factory<_i921.AttendanceCalendarProvider>(
      () => _i921.AttendanceCalendarProvider(gh<_i70.GetChurchesUseCase>()),
    );
    gh.lazySingleton<_i911.ChurchesProvider>(
      () => _i911.ChurchesProvider(gh<_i70.GetChurchesUseCase>()),
    );
    gh.lazySingleton<_i767.CoursesProvider>(
      () => _i767.CoursesProvider(
        gh<_i577.GetCoursesUseCase>(),
        gh<_i48.GetCourseDetailUseCase>(),
        gh<_i817.EnrollCourseUseCase>(),
        gh<_i246.GetMyCourseEnrollmentsUseCase>(),
        gh<_i169.CompleteCourseLessonUseCase>(),
        gh<_i994.GetCourseCertificateUseCase>(),
        gh<_i506.RecordCourseLessonVideoViewUseCase>(),
      ),
    );
    gh.lazySingleton<_i852.WorshipPlanProvider>(
      () => _i852.WorshipPlanProvider(
        gh<_i761.GetWorshipPlanUseCase>(),
        gh<_i521.PublishWorshipPlanUseCase>(),
        gh<_i813.DeleteWorshipPlanUseCase>(),
      ),
    );
    gh.factory<_i250.WorshipTemplateFormProvider>(
      () => _i250.WorshipTemplateFormProvider(
        gh<_i581.SaveWorshipTemplateUseCase>(),
        gh<_i938.ListTemplatePositionsUseCase>(),
        gh<_i808.ListTemplateGroupsUseCase>(),
      ),
    );
    gh.lazySingleton<_i181.WorshipTemplatesProvider>(
      () => _i181.WorshipTemplatesProvider(
        gh<_i241.ListWorshipTemplatesUseCase>(),
        gh<_i520.DeleteWorshipTemplateUseCase>(),
        gh<_i775.ListTemplateSourcesUseCase>(),
        gh<_i1071.CreatePlanFromTemplateUseCase>(),
      ),
    );
    gh.lazySingleton<_i367.KidsCheckinProvider>(
      () => _i367.KidsCheckinProvider(
        gh<_i756.GetKidsFamilyUseCase>(),
        gh<_i861.GetKidsServicesUseCase>(),
        gh<_i46.GetActiveKidsCheckinsUseCase>(),
        gh<_i816.PreCheckinKidsUseCase>(),
        gh<_i663.RespondKidAlertUseCase>(),
        gh<_i168.AddKidUseCase>(),
        gh<_i824.UpdateKidCareUseCase>(),
      ),
    );
    gh.lazySingleton<_i42.KidPickupPeopleProvider>(
      () => _i42.KidPickupPeopleProvider(
        gh<_i613.GetKidPickupPeopleUseCase>(),
        gh<_i706.AddKidPickupPersonUseCase>(),
        gh<_i389.UpdateKidPickupPhotoUseCase>(),
        gh<_i655.RemoveKidPickupPersonUseCase>(),
      ),
    );
    gh.lazySingleton<_i353.MemberCommunityProvider>(
      () => _i353.MemberCommunityProvider(
        gh<_i819.GetSpiritualProfileUseCase>(),
        gh<_i968.GetMemberBirthdaysUseCase>(),
      ),
    );
    gh.factory<_i779.DailyVerseSubmitProvider>(
      () => _i779.DailyVerseSubmitProvider(gh<_i563.DailyVerseRepository>()),
    );
    gh.factory<_i499.TeamPeopleProvider>(
      () => _i499.TeamPeopleProvider(
        gh<_i130.GetChannelPeopleUseCase>(),
        gh<_i879.RemoveTeamMemberUseCase>(),
      ),
    );
    gh.factory<_i432.TeamCandidatesProvider>(
      () => _i432.TeamCandidatesProvider(
        gh<_i346.GetTeamCandidatesUseCase>(),
        gh<_i873.AddTeamMembersUseCase>(),
      ),
    );
    gh.lazySingleton<_i913.CreateMemberChannelUseCase>(
      () => _i913.CreateMemberChannelUseCase(gh<_i731.MemberChatRepository>()),
    );
    gh.lazySingleton<_i599.DeleteMemberChannelUseCase>(
      () => _i599.DeleteMemberChannelUseCase(gh<_i731.MemberChatRepository>()),
    );
    gh.lazySingleton<_i191.GetMemberChatSettingsUseCase>(
      () =>
          _i191.GetMemberChatSettingsUseCase(gh<_i731.MemberChatRepository>()),
    );
    gh.lazySingleton<_i200.RenameMemberChannelUseCase>(
      () => _i200.RenameMemberChannelUseCase(gh<_i731.MemberChatRepository>()),
    );
    gh.lazySingleton<_i77.StartMemberDirectUseCase>(
      () => _i77.StartMemberDirectUseCase(gh<_i731.MemberChatRepository>()),
    );
    gh.lazySingleton<_i617.TestimoniesProvider>(
      () => _i617.TestimoniesProvider(
        gh<_i653.GetTestimoniesUseCase>(),
        gh<_i607.CreateTestimonyUseCase>(),
        gh<_i286.EncourageTestimonyUseCase>(),
      ),
    );
    gh.factory<_i482.ChurchPlanningProvider>(
      () => _i482.ChurchPlanningProvider(gh<_i321.GetChurchPlanningUseCase>()),
    );
    gh.lazySingleton<_i123.WorshipSettingsProvider>(
      () => _i123.WorshipSettingsProvider(
        gh<_i864.ListWorshipGroupsUseCase>(),
        gh<_i993.ListAvailableTeamsUseCase>(),
        gh<_i461.AddWorshipGroupUseCase>(),
        gh<_i187.RemoveWorshipGroupUseCase>(),
        gh<_i662.ListWorshipPositionsUseCase>(),
        gh<_i10.SaveWorshipPositionUseCase>(),
        gh<_i433.DeleteWorshipPositionUseCase>(),
      ),
    );
    gh.lazySingleton<_i326.WorshipReminderRulesProvider>(
      () => _i326.WorshipReminderRulesProvider(
        gh<_i1043.ListWorshipReminderRulesUseCase>(),
        gh<_i703.SaveWorshipReminderRuleUseCase>(),
        gh<_i965.DeleteWorshipReminderRuleUseCase>(),
        gh<_i241.ListWorshipTemplatesUseCase>(),
      ),
    );
    gh.lazySingleton<_i177.WorshipOrganizeProvider>(
      () => _i177.WorshipOrganizeProvider(
        gh<_i49.ListPlanSourcesUseCase>(),
        gh<_i338.ListSchedulePlansUseCase>(),
        gh<_i864.ListWorshipGroupsUseCase>(),
        gh<_i662.ListWorshipPositionsUseCase>(),
      ),
    );
    gh.lazySingleton<_i542.CacheDailyVerseEngagementUseCase>(
      () => _i542.CacheDailyVerseEngagementUseCase(
        gh<_i563.DailyVerseRepository>(),
      ),
    );
    gh.lazySingleton<_i964.GetTodayDailyVerseUseCase>(
      () => _i964.GetTodayDailyVerseUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.lazySingleton<_i721.RecordDailyVerseViewUseCase>(
      () => _i721.RecordDailyVerseViewUseCase(gh<_i563.DailyVerseRepository>()),
    );
    gh.lazySingleton<_i201.DailyVerseAssignmentProvider>(
      () =>
          _i201.DailyVerseAssignmentProvider(gh<_i563.DailyVerseRepository>()),
    );
    gh.factory<_i470.WorshipChartProvider>(
      () => _i470.WorshipChartProvider(
        gh<_i297.GetWorshipSongChartUseCase>(),
        gh<_i825.GetWorshipSongUseCase>(),
        gh<_i974.GetWorshipSongFilesUseCase>(),
        gh<_i1011.GetWorshipSongPreferencesUseCase>(),
        gh<_i840.SaveWorshipSongPreferencesUseCase>(),
        gh<_i113.SaveWorshipMemberPreferencesUseCase>(),
        gh<_i889.ResetWorshipSongPreferencesUseCase>(),
        gh<_i592.ChangeWorshipSongKeyUseCase>(),
      ),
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
    gh.lazySingleton<_i417.WorshipOrganizersProvider>(
      () => _i417.WorshipOrganizersProvider(
        gh<_i66.ListWorshipOrganizersUseCase>(),
        gh<_i410.AddWorshipOrganizerUseCase>(),
        gh<_i514.RemoveWorshipOrganizerUseCase>(),
      ),
    );
    gh.lazySingleton<_i434.WorshipSchedulingProvider>(
      () => _i434.WorshipSchedulingProvider(
        gh<_i338.ListSchedulePlansUseCase>(),
        gh<_i49.ListPlanSourcesUseCase>(),
        gh<_i762.CreateSchedulePlanUseCase>(),
      ),
    );
    gh.lazySingleton<_i450.HomeCommunityProvider>(
      () => _i450.HomeCommunityProvider(
        gh<_i575.GetPrayerRequestsUseCase>(),
        gh<_i653.GetTestimoniesUseCase>(),
        gh<_i935.TogglePrayUseCase>(),
        gh<_i286.EncourageTestimonyUseCase>(),
        gh<_i868.PrayerRequestsProvider>(),
        gh<_i617.TestimoniesProvider>(),
      ),
    );
    gh.lazySingleton<_i376.SmallGroupsProvider>(
      () => _i376.SmallGroupsProvider(
        gh<_i568.GetSmallGroupsUseCase>(),
        gh<_i591.GetSmallGroupDetailUseCase>(),
        gh<_i858.JoinSmallGroupUseCase>(),
        gh<_i733.LeaveSmallGroupUseCase>(),
        gh<_i427.ApproveSmallGroupMemberUseCase>(),
        gh<_i80.RecordSmallGroupSessionUseCase>(),
      ),
    );
    gh.factory<_i904.WorshipScheduleEditorProvider>(
      () => _i904.WorshipScheduleEditorProvider(
        gh<_i439.LoadSchedulePlanUseCase>(),
        gh<_i662.ListWorshipPositionsUseCase>(),
        gh<_i864.ListWorshipGroupsUseCase>(),
        gh<_i886.ListPlanAvailabilityUseCase>(),
        gh<_i464.AssignSchedulePersonUseCase>(),
        gh<_i747.RemoveSchedulePersonUseCase>(),
        gh<_i720.PublishSchedulePlanUseCase>(),
      ),
    );
    gh.lazySingleton<_i466.MemberAvatarProvider>(
      () => _i466.MemberAvatarProvider(
        gh<_i597.GetAvatarPresetsUseCase>(),
        gh<_i794.ChooseAvatarPresetUseCase>(),
        gh<_i277.ChooseAvatarInitialsUseCase>(),
        gh<_i21.UploadAvatarPhotoUseCase>(),
        gh<_i894.RemoveMemberAvatarUseCase>(),
        gh<_i166.MemberSettingsProvider>(),
        gh<_i23.MemberSessionProvider>(),
      ),
    );
    gh.lazySingleton<_i477.DailyVerseProvider>(
      () => _i477.DailyVerseProvider(
        gh<_i964.GetTodayDailyVerseUseCase>(),
        gh<_i721.RecordDailyVerseViewUseCase>(),
        gh<_i87.GetCachedDailyVerseVideoUseCase>(),
        gh<_i542.CacheDailyVerseEngagementUseCase>(),
        gh<_i892.GetDailyVerseEngagementUseCase>(),
        gh<_i426.ShareDailyVerseUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i153.RegisterModule {}

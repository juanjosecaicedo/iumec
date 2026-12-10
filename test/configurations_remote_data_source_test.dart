import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/sources/remote/app_config_remote_data_source.dart';
import 'package:iumec/data/sources/remote/volunteering_config_remote_data_source.dart';

void main() {
  group('Configuration remote data sources (key-value format)', () {
    final sampleKeyValuePayload = jsonEncode({
      'data': {
        'app_name': 'IUMEC Central',
        'app_logo': 'https://example.com/logo.png',
        'website_url': 'https://iumec.org',
        'facebook_url': 'https://facebook.com/iumec',
        'instagram_url': 'https://instagram.com/iumec',
        'tiktok_url': 'https://tiktok.com/@iumec',
        'youtube_url': 'https://youtube.com/@iumec',
        'membership_require_baptism': true,
        'volunteering_enabled': true,
        'volunteering_enforce_capacity': false,
        'volunteering_allow_waitlist': true,
        'volunteering_require_approval': true,
        'volunteering_allow_multiple_active_per_member': false,
        'volunteering_allow_self_withdrawal': true,
        'volunteering_withdrawal_notice_hours': 12,
        'volunteering_reminder_days_before_start': 3,
        'volunteering_auto_close_after_end_date': false,
        'volunteering_notify_coordinator_on_enrollment': false,
      },
    });

    test('AppConfigRemoteDataSource parses flat key-value data', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/configurations');
        return http.Response(sampleKeyValuePayload, 200);
      });

      final source = AppConfigRemoteDataSource(client);
      final config = await source.getConfigurations();

      expect(config.appName, 'IUMEC Central');
      expect(config.appLogo, 'https://example.com/logo.png');
      expect(config.websiteUrl, 'https://iumec.org');
      expect(config.facebookUrl, 'https://facebook.com/iumec');
      expect(config.instagramUrl, 'https://instagram.com/iumec');
      expect(config.tiktokUrl, 'https://tiktok.com/@iumec');
      expect(config.youtubeUrl, 'https://youtube.com/@iumec');
      expect(config.membershipRequireBaptism, isTrue);
    });

    test('VolunteeringConfigRemoteDataSource parses flat key-value data', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/configurations');
        expect(request.headers['Accept'], 'application/json');
        return http.Response(sampleKeyValuePayload, 200);
      });

      final source = VolunteeringConfigRemoteDataSource(client);
      final config = await source.getVolunteeringConfig();

      expect(config.enabled, isTrue);
      expect(config.enforceCapacity, isFalse);
      expect(config.allowWaitlist, isTrue);
      expect(config.requireApproval, isTrue);
      expect(config.allowMultipleActivePerMember, isFalse);
      expect(config.allowSelfWithdrawal, isTrue);
      expect(config.withdrawalNoticeHours, 12);
      expect(config.reminderDaysBeforeStart, 3);
      expect(config.autoCloseAfterEndDate, isFalse);
      expect(config.notifyCoordinatorOnEnrollment, isFalse);
    });
  });
}


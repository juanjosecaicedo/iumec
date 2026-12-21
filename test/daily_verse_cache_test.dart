import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/utils/media_cache_key.dart';
import 'package:iumec/data/repositories/daily_verse_repository_impl.dart';
import 'package:iumec/data/sources/local/daily_verse_today_cache.dart';
import 'package:iumec/data/sources/remote/daily_verse_content_remote_data_source.dart';
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart';
import 'package:iumec/data/sources/remote/daily_verse_video_uploader.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/daily_verse_freshness.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _thumb = 'https://bucket.s3.us-east-2.amazonaws.com/iumec/t/a.jpg';

String _signed(String url, DateTime signedAt, {int seconds = 21600}) {
  final d = signedAt.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  final amzDate = '${d.year}${two(d.month)}${two(d.day)}T${two(d.hour)}${two(d.minute)}${two(d.second)}Z';
  return '$url?X-Amz-Date=$amzDate&X-Amz-Expires=$seconds&X-Amz-Signature=abc';
}

DailyVerseToday _today({required String source, DateTime? fetchedAt, String? thumbnailUrl}) {
  return DailyVerseToday(
    enabled: true,
    source: source,
    date: '2026-12-20',
    fetchedAt: fetchedAt,
    verse: DailyVerse(
      id: 1,
      verseText: 'Texto',
      referenceBook: 'Salmos',
      referenceChapter: 1,
      referenceVerses: '1',
      formattedReference: 'Salmos 1:1',
      bibleVersion: 'RVR1960',
      thumbnailUrl: thumbnailUrl,
    ),
  );
}

Map<String, dynamic> _body({String source = 'scheduled', String? thumbnailUrl}) => {
      'data': {
        'id': '12',
        'type': 'daily_verses',
        'attributes': {
          'verse_text': 'Cuando pases por las aguas',
          'formatted_reference': 'Isaías 43:2',
          'bible_version': 'RVR1960',
          'thumbnail_url': thumbnailUrl,
        },
      },
      'meta': {'enabled': true, 'source': source, 'date': '2026-12-20'},
    };

void main() {
  group('DailyVerseFreshness', () {
    final fetched = DateTime(2026, 12, 20, 9);

    test('a published verse lasts until midnight', () {
      final today = _today(source: 'scheduled', fetchedAt: fetched);
      expect(today.freshUntil, DateTime(2026, 12, 21));
      expect(today.isFreshAt(DateTime(2026, 12, 20, 23, 59)), isTrue);
      expect(today.isFreshAt(DateTime(2026, 12, 21, 0, 1)), isFalse);
    });

    test('without a published verse it is checked again every 30 minutes', () {
      final today = _today(source: 'fallback_library', fetchedAt: fetched);
      expect(today.freshUntil, fetched.add(const Duration(minutes: 30)));
    });

    test('is renewed 15 minutes before a signed thumbnail expires', () {
      final signedAt = fetched.subtract(const Duration(hours: 1));
      final today = _today(
        source: 'scheduled',
        fetchedAt: fetched,
        thumbnailUrl: _signed(_thumb, signedAt),
      );
      final expected = signedAt.add(const Duration(hours: 6)).subtract(const Duration(minutes: 15));
      expect(today.freshUntil!.isAtSameMomentAs(expected), isTrue);
    });

    test('a verse built in memory never expires', () {
      expect(_today(source: 'none').isFreshAt(DateTime(2030)), isTrue);
    });

    test('stable cache key drops the signature', () {
      expect(stableMediaCacheKey(_signed(_thumb, DateTime(2026))), _thumb);
    });
  });

  group('DailyVerseRepositoryImpl cache', () {
    late int calls;
    late Map<String, dynamic> nextBody;
    late bool offline;

    DailyVerseRepositoryImpl repository() {
      final client = MockClient((req) async {
        calls++;
        if (offline) throw http.ClientException('offline');
        return http.Response.bytes(
          utf8.encode(jsonEncode(nextBody)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final content = DailyVerseContentRemoteDataSource(client);
      return DailyVerseRepositoryImpl(
        DailyVerseRemoteDataSource(client),
        content,
        DailyVerseVideoUploader(client, content),
        const DailyVerseTodayCache(),
      );
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      calls = 0;
      nextBody = _body();
      offline = false;
    });

    test('a launch reuses the stored verse instead of calling the API', () async {
      await repository().getToday(churchId: 4, memberId: 7);
      // Next launch: a new repository, same device storage.
      final again = await repository().getToday(churchId: 4, memberId: 7);
      expect(calls, 1);
      expect(again.verse?.formattedReference, 'Isaías 43:2');
    });

    test('forceRefresh (push, pull to refresh) always asks the server', () async {
      final repo = repository();
      await repo.getToday(churchId: 4);
      await repo.getToday(churchId: 4, forceRefresh: true);
      expect(calls, 2);
    });

    test('another viewer does not get the stored verse', () async {
      final repo = repository();
      await repo.getToday(churchId: 4, memberId: 7);
      await repo.getToday(churchId: 4, memberId: 8);
      expect(calls, 2);
    });

    test('expired links are renewed, and offline the stored copy is shown', () async {
      final repo = repository();
      final old = DateTime.now().subtract(const Duration(hours: 7));
      nextBody = _body(thumbnailUrl: _signed(_thumb, old));
      await repo.getToday(churchId: 4);

      offline = true;
      final res = await repo.getToday(churchId: 4);
      expect(calls, 2);
      expect(res.verse?.formattedReference, 'Isaías 43:2');
    });

    test('counters seen in the story are stored with the verse', () async {
      final repo = repository();
      await repo.getToday(churchId: 4);
      await repo.cacheEngagement(
        churchId: 4,
        engagement: const DailyVerseEngagementSummary(reactionsTotal: 9, commentsCount: 2),
      );
      final res = await repo.getToday(churchId: 4);
      expect(calls, 1);
      expect(res.engagement?.reactionsTotal, 9);
      expect(res.engagement?.commentsCount, 2);
    });
  });
}

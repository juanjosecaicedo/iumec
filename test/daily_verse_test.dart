import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/daily_verse_engagement_model.dart';
import 'package:iumec/data/models/daily_verse_model.dart';
import 'package:iumec/data/repositories/daily_verse_repository_impl.dart';
import 'package:iumec/data/sources/local/daily_verse_today_cache.dart';
import 'package:iumec/data/sources/remote/daily_verse_content_remote_data_source.dart';
import 'package:iumec/data/sources/remote/daily_verse_remote_data_source.dart';
import 'package:iumec/data/sources/remote/daily_verse_video_uploader.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_my_assignment.dart';
import 'package:iumec/domain/entities/daily_verse_video.dart';
import 'package:iumec/domain/repositories/daily_verse_repository.dart';
import 'package:iumec/domain/repositories/daily_verse_video_cache.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/usecases/cache_daily_verse_engagement_usecase.dart';
import 'package:iumec/domain/usecases/get_cached_daily_verse_video_usecase.dart';
import 'package:iumec/domain/usecases/get_daily_verse_engagement_usecase.dart';
import 'package:iumec/domain/usecases/get_today_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/share_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/watch_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart';
import 'package:iumec/presentation/providers/daily_verse_provider.dart';
import 'package:iumec/presentation/daily_verse/daily_verse_story_screen.dart';
import 'package:iumec/presentation/widgets/daily_verse/daily_verse_home_card.dart';
import 'support/daily_verse_fakes.dart';

class _FakeDailyVerseRepository implements DailyVerseRepository {
  DailyVerseToday? nextToday;
  bool shouldThrowOnView = false;
  int getTodayCalls = 0;
  final List<RecordDailyVerseViewParams> recordedViews = [];

  @override
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
  }) async {
    getTodayCalls++;
    return nextToday ??
        const DailyVerseToday(
          enabled: true,
          source: 'none',
          date: '2026-11-10',
        );
  }

  DailyVerseEngagementSummary? cachedEngagement;

  @override
  Future<void> cacheEngagement({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required DailyVerseEngagementSummary engagement,
  }) async {
    cachedEngagement = engagement;
  }

  @override
  Future<void> recordView(RecordDailyVerseViewParams params) async {
    if (shouldThrowOnView) {
      throw const NetworkFailure();
    }
    recordedViews.add(params);
  }

  DailyVerseMyAssignmentResponse? nextMyAssignment;

  @override
  Future<DailyVerseMyAssignmentResponse> getMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    return nextMyAssignment ??
        const DailyVerseMyAssignmentResponse(
          hasAssignment: false,
        );
  }

  @override
  Future<void> respondAssignment({
    required String token,
    required String decision,
    String? reason,
  }) async {}

  @override
  Future<DailyVerseUploadedVideo> uploadVideo({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  }) async {
    onProgress(1);
    return DailyVerseUploadedVideo(
      path: 'daily-verses/videos/test.mp4',
      originalName: file.name,
      mimeType: file.mimeType,
      sizeBytes: file.sizeBytes,
    );
  }

  @override
  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    return DailyVerse(
      id: 99,
      verseText: data['verse_text'] as String? ?? 'Texto',
      referenceBook: data['reference_book'] as String? ?? 'PSA',
      referenceChapter: (data['reference_chapter'] as num?)?.toInt() ?? 1,
      referenceVerses: data['reference_verses'] as String? ?? '1',
      formattedReference: 'Salmos 1:1',
      bibleVersion: data['bible_version'] as String? ?? 'RVR1960',
    );
  }
}

DailyVerseRepositoryImpl _repoFor(DailyVerseRemoteDataSource ds, http.Client client) {
  final content = DailyVerseContentRemoteDataSource(client);
  return DailyVerseRepositoryImpl(
    ds,
    content,
    DailyVerseVideoUploader(client, content),
    const DailyVerseTodayCache(),
  );
}

class _FakeVideoCache implements DailyVerseVideoCache {
  final List<String> prefetchedUrls = [];

  @override
  Future<String?> getCachedVideoPath(String videoUrl) async => null;

  @override
  Future<void> prefetchVideo(String videoUrl) async {
    prefetchedUrls.add(videoUrl);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DailyVerseModel JSON:API Parsing', () {
    test('parses active scheduled verse and round-trips toJson', () {
      final json = {
        'data': {
          'id': '42',
          'type': 'daily_verses',
          'attributes': {
            'source_type': 'daily_verse',
            'verse_date': '2026-11-10',
            'verse_text': 'Jehová es mi pastor; nada me faltará.',
            'reference_book': 'Salmos',
            'reference_chapter': 23,
            'reference_verses': '1',
            'formatted_reference': 'Salmos 23:1',
            'bible_version': 'RVR1960',
            'video_url': 'https://cdn.example.com/verse.mp4',
            'thumbnail_url': 'https://cdn.example.com/thumb.jpg',
            'video_duration_seconds': 35,
            'theme_background_type': 'gradient',
            'theme_background_color': '#1E3A8A',
            'theme_background_gradient_end': '#3B82F6',
            'theme_text_color': '#FFFFFF',
            'theme_font': 'serif',
            'theme_alignment': 'center',
            'member_id': 7,
            'member_name': 'Carlos Ruiz',
            'member_church_id': 2,
            'member_church_name': 'Sede Central',
            'published_at': '2026-11-10T11:00:00Z',
          },
        },
        'meta': {
          'enabled': true,
          'source': 'scheduled',
          'date': '2026-11-10',
          'app_config': {
            'story_duration_seconds': 9,
            'video_autoplay': false,
            'metrics_enabled': true,
            'timezone': 'America/Bogota',
          },
        },
      };

      final parsed = DailyVerseTodayModel.fromJson(json);

      expect(parsed.enabled, isTrue);
      expect(parsed.isOptedOut, isFalse);
      expect(parsed.hasVerse, isTrue);
      expect(parsed.source, 'scheduled');
      expect(parsed.appConfig.storyDurationSeconds, 9);
      expect(parsed.appConfig.videoAutoplay, isFalse);
      expect(parsed.verse?.id, 42);
      expect(parsed.verse?.formattedReference, 'Salmos 23:1');
      expect(parsed.verse?.hasVideo, isTrue);
      expect(parsed.verse?.themeFont, 'serif');
      expect(parsed.verse?.memberChurchName, 'Sede Central');

      final serialized = parsed.toJson();
      final reparsed = DailyVerseTodayModel.fromJson(serialized);
      expect(reparsed.verse?.verseText, parsed.verse?.verseText);
      expect(reparsed.verse?.id, 42);
    });

    test('parses book key with value and label, displaying label in reference', () {
      final json = {
        'id': '99',
        'type': 'daily_verses',
        'attributes': {
          'source_type': 'daily_verse',
          'verse_text': 'En el principio...',
          'reference_book': 'genesis',
          'book': {
            'value': 'genesis',
            'label': 'Génesis',
          },
          'reference_chapter': 1,
          'reference_verses': '1',
          'formatted_reference': 'Génesis 1:1',
          'bible_version': 'RVR1960',
        },
      };

      final model = DailyVerseModel.fromJson(json);
      expect(model.referenceBook, 'genesis');
      expect(model.bookLabel, 'Génesis');
      expect(model.displayBook, 'Génesis');
      expect(model.displayReference, 'Génesis 1:1 · RVR1960');
    });

    test('parses opted_out response cleanly with null verse', () {
      final json = {
        'data': null,
        'meta': {
          'enabled': false,
          'source': 'opted_out',
          'date': '2026-11-10',
          'app_config': {
            'story_duration_seconds': 8,
            'video_autoplay': true,
            'metrics_enabled': true,
            'timezone': 'America/Bogota',
          },
        },
      };

      final parsed = DailyVerseTodayModel.fromJson(json);
      expect(parsed.enabled, isFalse);
      expect(parsed.isOptedOut, isTrue);
      expect(parsed.hasVerse, isFalse);
      expect(parsed.verse, isNull);
    });
  });

  group('DailyVerseRemoteDataSource', () {
    test(
      'calls /today without X-Church-Id and includes X-Public-Api-Key',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/v1/public/daily-verses/today');
          expect(request.url.queryParameters['church_id'], '3');
          expect(request.url.queryParameters['member_id'], '15');
          expect(request.headers.containsKey('X-Church-Id'), isFalse);
          expect(request.headers['X-Public-Api-Key'], isNotEmpty);

          return http.Response(
            jsonEncode({
              'data': {
                'id': '9',
                'type': 'daily_verse_fallback_verses',
                'attributes': {
                  'source_type': 'fallback',
                  'verse_text': 'Todo lo puedo en Cristo',
                  'reference_book': 'Filipenses',
                  'reference_chapter': 4,
                  'reference_verses': '13',
                  'formatted_reference': 'Filipenses 4:13',
                  'bible_version': 'NVI',
                  'theme_background_type': 'solid',
                  'theme_background_color': '#065F46',
                  'theme_text_color': '#FFFFFF',
                  'theme_font': 'sans',
                  'theme_alignment': 'left',
                },
              },
              'meta': {
                'enabled': true,
                'source': 'fallback_library',
                'date': '2026-11-10',
                'app_config': {
                  'story_duration_seconds': 8,
                  'video_autoplay': true,
                  'metrics_enabled': true,
                  'timezone': 'America/Bogota',
                },
              },
            }),
            200,
          );
        });

        final ds = DailyVerseRemoteDataSource(client);
        final repo = _repoFor(ds, client);
        final useCase = GetTodayDailyVerseUseCase(repo);

        final res = await useCase(
          const GetTodayDailyVerseParams(churchId: 3, memberId: 15),
        );
        expect(res.isPlanB, isTrue);
        expect(res.verse?.isFallback, isTrue);
        expect(res.verse?.hasVideo, isFalse);
      },
    );

    test(
      'posts view open event with story_index and idempotency_key',
      () async {
        late Map<String, dynamic> sentBody;
        final client = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/public/daily-verses/9/views');
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({'message': 'ok', 'queued': true}),
            202,
          );
        });

        final ds = DailyVerseRemoteDataSource(client);
        final useCase = RecordDailyVerseViewUseCase(
          _repoFor(ds, client),
        );

        await useCase(
          const RecordDailyVerseViewParams(
            verseId: 9,
            storyIndex: 2,
            sourceType: 'daily_verse',
            churchId: 4,
            videoProgressPercent: 80,
            idempotencyKey: 'session_1_s2',
          ),
        );

        expect(sentBody['story_index'], 2);
        expect(sentBody['church_id'], 4);
        expect(sentBody['video_progress_percent'], 80);
        expect(sentBody['idempotency_key'], 'session_1_s2');
      },
    );
  });

  group('DailyVerseProvider & UI', () {
    test(
      'loadToday does not record views, and recordStoryOpen is non-blocking on errors',
      () async {
        final repo = _FakeDailyVerseRepository()
          ..nextToday = const DailyVerseToday(
            enabled: true,
            source: 'scheduled',
            date: '2026-11-10',
            appConfig: DailyVerseAppConfig(metricsEnabled: true),
            verse: DailyVerse(
              id: 5,
              verseText: 'El Señor es mi luz',
              referenceBook: 'Salmos',
              referenceChapter: 27,
              referenceVerses: '1',
              formattedReference: 'Salmos 27:1',
              bibleVersion: 'RVR1960',
            ),
          );
        final provider = DailyVerseProvider(
          GetTodayDailyVerseUseCase(repo),
          RecordDailyVerseViewUseCase(repo),
          GetCachedDailyVerseVideoUseCase(_FakeVideoCache()),
          CacheDailyVerseEngagementUseCase(repo),
          GetDailyVerseEngagementUseCase(FakeVerseEngagement()),
          ShareDailyVerseUseCase(FakeVerseEngagement()),
        );

        await provider.loadToday(churchId: 1);
        expect(repo.getTodayCalls, 1);
        expect(repo.recordedViews, isEmpty);

        // Even if repo throws NetworkFailure, recordStoryOpen must not throw
        repo.shouldThrowOnView = true;
        provider.recordStoryOpen(
          verse: provider.verse!,
          storyIndex: 1,
          sessionKey: 'sess_1',
          churchId: 1,
        );
        await Future<void>.delayed(Duration.zero);
      },
    );

    testWidgets(
      'DailyVerseHomeCard hides on opt-out and renders active card with tap',
      (tester) async {
        var opened = false;

        // Opted out renders SizedBox.shrink()
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DailyVerseHomeCard(
                today: const DailyVerseToday(
                  enabled: false,
                  source: 'opted_out',
                  date: '2026-11-10',
                ),
                isLoading: false,
                error: null,
                onRetry: () {},
                onOpenStory: (_) => opened = true,
              ),
            ),
          ),
        );
        expect(find.text('Versículo del día'), findsNothing);

        // Empty state (Plan B = none)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DailyVerseHomeCard(
                today: const DailyVerseToday(
                  enabled: true,
                  source: 'none',
                  date: '2026-11-10',
                ),
                isLoading: false,
                error: null,
                onRetry: () {},
                onOpenStory: (_) => opened = true,
              ),
            ),
          ),
        );
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'Sin versículo programado para hoy.' ||
                    w.data == 'No verse scheduled for today.'),
          ),
          findsOneWidget,
        );

        // Active verse card
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            home: Scaffold(
              body: DailyVerseHomeCard(
                today: const DailyVerseToday(
                  enabled: true,
                  source: 'scheduled',
                  date: '2026-11-10',
                  verse: DailyVerse(
                    id: 1,
                    verseText: 'Porque de tal manera amó Dios al mundo',
                    referenceBook: 'Juan',
                    referenceChapter: 3,
                    referenceVerses: '16',
                    formattedReference: 'Juan 3:16',
                    bibleVersion: 'RVR1960',
                    memberName: 'María López',
                    memberChurchName: 'IUMEC Norte',
                  ),
                ),
                isLoading: false,
                error: null,
                onRetry: () {},
                onOpenStory: (_) => opened = true,
              ),
            ),
          ),
        );

        expect(find.text('Porque de tal manera amó Dios al mundo'), findsOneWidget);
        expect(find.text('Juan 3:16 · RVR1960'), findsOneWidget);
        expect(find.text('María López'), findsOneWidget);
        expect(find.text('IUMEC Norte'), findsOneWidget);

        await tester.tap(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'Leer historia' || w.data == 'Read story'),
          ),
        );
        await tester.pump();
        expect(opened, isTrue);
      },
    );

    testWidgets(
      'DailyVerseHomeCard offers to like, comment and share, with the totals',
      (tester) async {
        final summary = DailyVerseEngagementSummaryModel.fromJson({
          'reactions': {'love': 30, 'amen': 12},
          'reactions_total': 42,
          'comments_count': 12,
          'shares_count': 8,
          'my_reaction': 'love',
        });
        expect(summary.sharesCount, 8);

        sl.registerSingleton(WatchDailyVerseUseCase(FakeVerseLive()));
        addTearDown(sl.reset);
        final repo = _FakeDailyVerseRepository();
        final verses = DailyVerseProvider(
          GetTodayDailyVerseUseCase(repo),
          RecordDailyVerseViewUseCase(repo),
          GetCachedDailyVerseVideoUseCase(_FakeVideoCache()),
          CacheDailyVerseEngagementUseCase(repo),
          GetDailyVerseEngagementUseCase(FakeVerseEngagement()),
          ShareDailyVerseUseCase(FakeVerseEngagement()),
        );
        await tester.pumpWidget(
          MaterialApp(
            builder: (_, child) => ChangeNotifierProvider.value(value: verses, child: child),
            locale: const Locale('es'),
            home: Scaffold(
              body: DailyVerseHomeCard(
                today: DailyVerseToday(
                  enabled: true,
                  source: 'scheduled',
                  date: '2026-11-10',
                  verse: const DailyVerse(
                    id: 1,
                    verseText: 'La paz os dejo, mi paz os doy',
                    referenceBook: 'Juan',
                    referenceChapter: 14,
                    referenceVerses: '27',
                    formattedReference: 'Juan 14:27',
                    bibleVersion: 'RVR1960',
                  ),
                  engagement: summary,
                ),
                isLoading: false,
                error: null,
                onRetry: () {},
                onOpenStory: (_) {},
              ),
            ),
          ),
        );

        expect(find.text('8'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
        expect(find.byIcon(LucideIcons.messageCircle), findsOneWidget);
        expect(find.byIcon(LucideIcons.share), findsOneWidget);
      },
    );

    testWidgets(
      'DailyVerseStoryScreen records Story 1 open and closes on swipe down',
      (tester) async {
        final repo = _FakeDailyVerseRepository()
          ..nextToday = const DailyVerseToday(
            enabled: true,
            source: 'scheduled',
            date: '2026-11-10',
            appConfig: DailyVerseAppConfig(
              storyDurationSeconds: 8,
              metricsEnabled: true,
            ),
            verse: DailyVerse(
              id: 77,
              verseText: 'En el principio era el Verbo',
              referenceBook: 'Juan',
              referenceChapter: 1,
              referenceVerses: '1',
              formattedReference: 'Juan 1:1',
              bibleVersion: 'RVR1960',
              memberName: 'Ana Gómez',
              memberChurchName: 'Sede Central',
            ),
          );

        final provider = DailyVerseProvider(
          GetTodayDailyVerseUseCase(repo),
          RecordDailyVerseViewUseCase(repo),
          GetCachedDailyVerseVideoUseCase(_FakeVideoCache()),
          CacheDailyVerseEngagementUseCase(repo),
          GetDailyVerseEngagementUseCase(FakeVerseEngagement()),
          ShareDailyVerseUseCase(FakeVerseEngagement()),
        );
        await provider.loadToday(churchId: 9);

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: MaterialApp(
              home: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DailyVerseStoryScreen(
                          today: provider.today!,
                          churchId: 9,
                        ),
                      ),
                    );
                  },
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Abrir'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(DailyVerseStoryScreen), findsOneWidget);
        expect(find.text('“En el principio era el Verbo”'), findsOneWidget);
        expect(repo.recordedViews.length, 1);
        expect(repo.recordedViews.first.storyIndex, 1);
        expect(repo.recordedViews.first.verseId, 77);
        expect(repo.recordedViews.first.churchId, 9);

        // Long-press pause holds Story 1 open past its 8s duration without closing
        final holdGesture = await tester.startGesture(
          tester.getCenter(find.byType(DailyVerseStoryScreen)),
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(seconds: 9));
        expect(find.byType(DailyVerseStoryScreen), findsOneWidget);
        await holdGesture.up();
        await tester.pump();

        // Swipe down past threshold to dismiss story viewer
        await tester.drag(
          find.byType(DailyVerseStoryScreen),
          const Offset(0, 240),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DailyVerseStoryScreen), findsNothing);
      },
    );

    testWidgets(
      'DailyVerseStoryScreen navigates Story 1 <-> Story 2 and records Story 2 open',
      (tester) async {
        final repo = _FakeDailyVerseRepository()
          ..nextToday = const DailyVerseToday(
            enabled: true,
            source: 'scheduled',
            date: '2026-11-10',
            appConfig: DailyVerseAppConfig(
              storyDurationSeconds: 5,
              metricsEnabled: true,
            ),
            verse: DailyVerse(
              id: 88,
              verseText: 'El Señor te bendiga y te guarde',
              referenceBook: 'Números',
              referenceChapter: 6,
              referenceVerses: '24',
              formattedReference: 'Números 6:24',
              bibleVersion: 'RVR1960',
              videoUrl: 'https://cdn.example.com/verse88.mp4',
              videoDurationSeconds: 20,
            ),
          );

        final videoCache = _FakeVideoCache();
        final provider = DailyVerseProvider(
          GetTodayDailyVerseUseCase(repo),
          RecordDailyVerseViewUseCase(repo),
          GetCachedDailyVerseVideoUseCase(videoCache),
          CacheDailyVerseEngagementUseCase(repo),
          GetDailyVerseEngagementUseCase(FakeVerseEngagement()),
          ShareDailyVerseUseCase(FakeVerseEngagement()),
        );
        await provider.loadToday(churchId: 5);

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: MaterialApp(
              locale: const Locale('es'),
              home: DailyVerseStoryScreen(today: provider.today!, churchId: 5),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('“El Señor te bendiga y te guarde”'), findsOneWidget);
        expect(videoCache.prefetchedUrls, [
          'https://cdn.example.com/verse88.mp4',
        ]);
        expect(repo.recordedViews.map((e) => e.storyIndex).toList(), [1]);

        // Tap right (> 30% width) -> advances to Story 2 and records Story 2 open
        final size = tester.getSize(find.byType(DailyVerseStoryScreen));
        await tester.tapAt(Offset(size.width * 0.8, size.height * 0.5));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(repo.recordedViews.map((e) => e.storyIndex).toList(), [1, 2]);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'No pudimos reproducir el video en este momento.' ||
                    w.data == 'We could not play the video right now.'),
          ),
          findsOneWidget,
        );
        expect(find.text('El Señor te bendiga y te guarde'), findsNothing);

        // Tap left (< 30% width) -> goes back to Story 1 without duplicating Story 1 open
        await tester.tapAt(Offset(size.width * 0.1, size.height * 0.5));
        await tester.pump();
        expect(find.text('“El Señor te bendiga y te guarde”'), findsOneWidget);
        expect(repo.recordedViews.map((e) => e.storyIndex).toList(), [1, 2]);
      },
    );

    testWidgets('DailyVerseStoryScreen displays share button and triggers onShare', (tester) async {
      String? sharedContent;
      String? sharedSubject;

      const verse = DailyVerse(
        id: 77,
        verseText: 'En el principio era el Verbo',
        referenceBook: 'JHN',
        referenceChapter: 1,
        referenceVerses: '1',
        formattedReference: 'Juan 1:1',
        bibleVersion: 'RVR1960',
        memberName: 'Samuel Paz',
        memberChurchName: 'IUMEC Central',
      );

      const today = DailyVerseToday(
        enabled: true,
        source: 'scheduled',
        date: '2026-11-23',
        verse: verse,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          home: Scaffold(
            body: DailyVerseStoryScreen(
              today: today,
              onShare: (text, {subject}) async {
                sharedContent = text;
                sharedSubject = subject;
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final shareButton = find.byIcon(LucideIcons.share2);
      expect(shareButton, findsOneWidget);

      await tester.tap(shareButton);
      await tester.pump();

      expect(sharedContent, isNotNull);
      expect(sharedContent, contains('«En el principio era el Verbo»'));
      expect(sharedContent, contains('— Juan 1:1 (RVR1960)'));
      expect(sharedContent, contains('Samuel Paz'));
      expect(sharedSubject, contains('Juan 1:1'));
    });
  });
}

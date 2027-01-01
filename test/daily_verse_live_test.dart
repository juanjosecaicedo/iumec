import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/data/models/daily_verse_model.dart';
import 'package:iumec/data/repositories/daily_verse_live_repository_impl.dart';
import 'package:iumec/data/sources/remote/chat_realtime_remote_data_source.dart';
import 'package:iumec/data/sources/remote/member_chat_remote_data_source.dart';
import 'package:iumec/data/sources/remote/pusher_socket.dart';
import 'package:iumec/data/sources/remote/worship_api.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/daily_verse_live_event.dart';
import 'package:iumec/domain/repositories/daily_verse_repository.dart';
import 'package:iumec/domain/usecases/cache_daily_verse_engagement_usecase.dart';
import 'package:iumec/domain/usecases/get_cached_daily_verse_video_usecase.dart';
import 'package:iumec/domain/usecases/get_daily_verse_engagement_usecase.dart';
import 'package:iumec/domain/usecases/get_today_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/record_daily_verse_view_usecase.dart';
import 'package:iumec/domain/usecases/set_daily_verse_reaction_usecase.dart';
import 'package:iumec/domain/usecases/share_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/watch_daily_verse_usecase.dart';
import 'package:iumec/presentation/daily_verse/daily_verse_story_screen.dart';
import 'package:iumec/presentation/providers/daily_verse_engagement_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_provider.dart';
import 'package:iumec/presentation/widgets/daily_verse/daily_verse_home_card_content.dart';
import 'chat/chat_realtime_test.dart' show FakeWs, settle;
import 'support/daily_verse_fakes.dart';

const _ws = ChatRealtimeConfig(key: 'k', host: 'ws.example.com', port: 443, secure: true);

class _Verses implements DailyVerseRepository {
  final DailyVerseToday today;
  _Verses({String sourceType = 'daily_verse'})
    : today = DailyVerseToday(
        enabled: true,
        source: 'scheduled',
        date: '2027-01-01',
        appConfig: const DailyVerseAppConfig(engagement: DailyVerseEngagementConfig(reactionsEnabled: true), realtime: _ws),
        verse: DailyVerse(
          id: 5,
          sourceType: sourceType,
          verseText: 'Todo lo puedo en Cristo',
          referenceBook: 'Filipenses',
          referenceChapter: 4,
          referenceVerses: '13',
          formattedReference: 'Filipenses 4:13',
          bibleVersion: 'RVR1960',
        ),
        engagement: const DailyVerseEngagementSummary(reactions: {'love': 7}, reactionsTotal: 7, myReaction: 'love'),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getTodayDailyVerse || invocation.memberName == #getToday
      ? Future.value(today)
      : Future<void>.value();
}

class _NoVideo implements GetCachedDailyVerseVideoUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value();
}

Future<DailyVerseProvider> _provider(FakeVerseEngagement engagement, {String sourceType = 'daily_verse'}) async {
  final repo = _Verses(sourceType: sourceType);
  final provider = DailyVerseProvider(
    GetTodayDailyVerseUseCase(repo),
    RecordDailyVerseViewUseCase(repo),
    _NoVideo(),
    CacheDailyVerseEngagementUseCase(repo),
    GetDailyVerseEngagementUseCase(engagement),
    ShareDailyVerseUseCase(engagement),
  );
  await provider.loadToday(memberId: 9);
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(GetIt.instance.reset);

  test('a visitor hears the totals without asking the API as a member', () async {
    final asked = <String>[];
    final api = WorshipApi(MockClient((req) async {
      asked.add(req.url.path);
      return http.Response('{}', 401);
    }));
    final ws = FakeWs();
    final uris = <Uri>[];
    final repository = DailyVerseLiveRepositoryImpl(
      ChatRealtimeRemoteDataSource(api, MemberChatRemoteDataSource(api), PusherSocket.test((uri) {
        uris.add(uri);
        return ws;
      })),
    );
    final events = <DailyVerseLiveEvent>[];
    final sub = repository.watch(_ws).listen(events.add);
    await settle();
    ws.say('pusher:connection_established', {'socket_id': '1.2'});
    await settle();
    ws.say('pusher_internal:subscription_succeeded', {}, channel: 'daily-verse');
    ws.say('daily-verse.engagement', {
      'id': 5,
      'reactions': {'love': 8},
      'reactions_total': 8,
      'comments_count': 2,
      'shares_count': 3,
    }, channel: 'daily-verse');
    ws.say('something.new', {'id': 5}, channel: 'daily-verse');
    await settle();

    expect(uris.single.host, 'ws.example.com');
    expect(asked, isEmpty);
    expect(events, hasLength(2));
    expect(events.first, isA<DailyVerseLiveConnected>());
    final changed = events.last as DailyVerseTotalsChanged;
    expect((changed.verseId, changed.totals.reactionsTotal, changed.totals.sharesCount), (5, 8, 3));
    await sub.cancel();
  });

  test('the stored verse remembers where the WebSocket is', () {
    final model = DailyVerseAppConfigModel.fromJson({
      'realtime': {'key': 'k', 'host': 'ws.example.com', 'port': 443, 'scheme': 'https'},
    });
    final stored = jsonDecode(jsonEncode(model.toJson())) as Map<String, dynamic>;
    expect(DailyVerseAppConfigModel.fromJson(stored).realtime!.uri, _ws.uri);
  });

  test('a share is counted once, as the member, and never for a fallback verse', () async {
    final engagement = FakeVerseEngagement();
    final provider = await _provider(engagement);
    expect(await provider.countShare(provider.verse!), 1);
    expect(provider.today!.engagement!.sharesCount, 1);
    expect(engagement.sharedBy.single.memberId, 9);

    engagement.offline = true;
    expect(await provider.countShare(provider.verse!), isNull);
    expect(provider.today!.engagement!.sharesCount, 1);

    final other = FakeVerseEngagement();
    final fallback = await _provider(other, sourceType: 'fallback');
    expect(await fallback.countShare(fallback.verse!), isNull);
    fallback.applyLive(const DailyVerseTotalsChanged(5, DailyVerseEngagementSummary(reactionsTotal: 90)));
    expect(fallback.today!.engagement!.reactionsTotal, 7);
    expect(other.sharedBy, isEmpty);
  });

  testWidgets('the home rolls with the others and counts a copied verse', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final live = FakeVerseLive();
    GetIt.instance.registerSingleton(WatchDailyVerseUseCase(live));
    final engagement = FakeVerseEngagement();
    final provider = await _provider(engagement);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: appLocalizationDelegates,
        home: ChangeNotifierProvider.value(
          value: provider,
          child: Scaffold(
            body: Consumer<DailyVerseProvider>(
              builder: (_, verses, _) => DailyVerseHomeCardContent(
                state: verses.today!, verse: verses.verse!, onOpenStory: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);

    live.events.add(const DailyVerseTotalsChanged(5, DailyVerseEngagementSummary(reactionsTotal: 8, commentsCount: 2)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('8'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(provider.today!.engagement!.myReaction, 'love');

    await tester.tap(find.byTooltip('Compartir'));
    await tester.pumpAndSettle();
    expect(engagement.sharedBy, isEmpty);
    await tester.tap(find.text('Copiar texto'));
    await tester.pumpAndSettle();
    expect(engagement.sharedBy, hasLength(1));
    expect(provider.today!.engagement!.sharesCount, 1);
    await tester.pump(const Duration(seconds: 5));
  });

  for (final size in const [Size(320, 640), Size(700, 1000), Size(1000, 700), Size(1440, 900)]) {
    testWidgets('the story shows the shares live at ${size.width.toInt()} wide', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final live = FakeVerseLive();
      final engagement = FakeVerseEngagement();
      GetIt.instance.registerFactory(
        () => DailyVerseEngagementProvider(
          SetDailyVerseReactionUseCase(engagement),
          GetDailyVerseEngagementUseCase(engagement),
          WatchDailyVerseUseCase(live),
        ),
      );
      final provider = await _provider(engagement);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            locale: const Locale('es'),
            supportedLocales: const [Locale('es'), Locale('en')],
            localizationsDelegates: appLocalizationDelegates,
            home: DailyVerseStoryScreen(today: provider.today!, memberId: 9),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      live.events.add(const DailyVerseTotalsChanged(5, DailyVerseEngagementSummary(reactionsTotal: 8, sharesCount: 1284)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('1284'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}

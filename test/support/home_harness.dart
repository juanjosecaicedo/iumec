import 'package:iumec/core/di/injection.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_service.dart';
import 'package:iumec/domain/entities/daily_challenge.dart';
import 'package:iumec/domain/entities/daily_challenge_summary.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/entities/news_live_event.dart';
import 'package:iumec/domain/entities/prayer_request.dart';
import 'package:iumec/domain/entities/public_event.dart';
import 'package:iumec/domain/entities/testimony.dart';
import 'package:iumec/domain/entities/word_search_map.dart';
import 'package:iumec/domain/repositories/news_engagement_repository.dart';
import 'package:iumec/domain/repositories/news_live_repository.dart';
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart';
import 'package:iumec/domain/usecases/share_news_usecase.dart';
import 'package:iumec/domain/usecases/watch_daily_verse_usecase.dart';
import 'package:iumec/domain/usecases/watch_news_usecase.dart';
import 'package:iumec/presentation/providers/app_config_provider.dart';
import 'package:iumec/presentation/providers/auth_provider.dart';
import 'package:iumec/presentation/providers/churches_provider.dart';
import 'package:iumec/presentation/providers/daily_challenge_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_assignment_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_provider.dart';
import 'package:iumec/presentation/providers/events_provider.dart';
import 'package:iumec/presentation/providers/home_community_provider.dart';
import 'package:iumec/presentation/providers/loadable.dart';
import 'package:iumec/presentation/providers/member_birthday_provider.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/providers/news_engagement_provider.dart';
import 'package:iumec/presentation/providers/news_provider.dart';
import 'package:iumec/presentation/providers/word_search_map_provider.dart';
import 'package:iumec/presentation/providers/worship_next_service_provider.dart';
import 'package:iumec/presentation/widgets/home/home_body.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'fake_daily_verse_assignments.dart';
import 'daily_verse_fakes.dart';

abstract class _Fake extends ChangeNotifier {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeAuth extends _Fake implements AuthProvider {
  @override
  bool get isAuthenticated => false;
}

class FakeMember extends _Fake implements MemberSessionProvider {
  @override
  final MemberProfile? profile;
  FakeMember(this.profile);
  @override
  bool get initialized => true;
  @override
  Future<void> init() async {}
}

class FakeVerse extends _Fake implements DailyVerseProvider {
  @override
  DailyVerseToday? today;
  FakeVerse(this.today);
  @override
  bool get isOptedOut => false;
  @override
  bool get loading => false;
}

class FakeChurches extends _Fake implements ChurchesProvider {
  @override
  List<Church> get churches => const [
    Church(
      id: '4',
      name: 'IUMEC Guachené Luz y Verdad',
      services: [ChurchService(id: '1', name: 'Culto', startTime: '18:00', endTime: '20:00', day: 2)],
    ),
  ];
}

class FakeEvents extends _Fake implements EventsProvider {
  @override
  List<PublicEvent> events = [
    PublicEvent.fromJson({
      'id': 1,
      'title': 'Vigilia de fin de año',
      'start_date': DateTime.now().add(const Duration(days: 20)).toIso8601String(),
      'location': 'Guachené Luz y Verdad',
    }),
  ];
}

class FakeNewsFeed extends _Fake implements NewsProvider {
  @override
  List<News> items;
  @override
  bool isFiltered = false;
  FakeNewsFeed(this.items);
  @override
  bool get loading => false;
  @override
  Future<bool> refreshLive({int? memberId, String? documentNumber}) async => false;
  void show(List<News> next, {bool filtered = false}) {
    items = next;
    isFiltered = filtered;
    notifyListeners();
  }
}

class FakeConfig extends _Fake implements AppConfigProvider {}

class FakeNextService extends _Fake implements WorshipNextServiceProvider {
  @override
  Future<void> load({bool force = false}) async {}
}

class FakeBirthday extends _Fake implements MemberBirthdayProvider {
  @override
  bool get showCard => false;
  @override
  bool get shouldCelebrate => false;
  @override
  Future<void> check(int memberId) async {}
}

class FakeChallenge extends _Fake implements DailyChallengeProvider {
  final bool pending;
  FakeChallenge({required this.pending});
  @override
  Future<void> load({bool silent = false}) async {}
  @override
  DailyChallengeToday get today => DailyChallengeToday(
    date: DateTime(2026, 12, 28),
    enabled: true,
    stats: const DailyChallengeStats(currentStreak: 32, totalPoints: 5066),
    settings: const DailyChallengeSettings(),
    questions: [
      DailyChallengeQuestion(
        id: 1,
        date: DateTime(2026, 12, 28),
        number: 1,
        total: 1,
        state: pending ? DailyChallengeQuestionState.current : DailyChallengeQuestionState.answered,
        difficulty: 'easy',
        points: 10,
        question: '¿Quién interpretó los sueños del faraón?',
      ),
    ],
  );
}

class FakeWordSearch extends _Fake implements WordSearchMapProvider {
  @override
  final Loadable<WordSearchMap> map = Loadable();
  @override
  Future<void> refresh() => map.run(
    () async => const WordSearchMap(
      stats: WordSearchStats(totalStars: 189, possibleStars: 300, completedLevels: 74, currentNumber: 75),
      next: WordSearchLevelRef(
        id: 75,
        number: 75,
        title: 'Éxodo',
        worldId: 1,
        worldTitle: 'El Éxodo',
        difficulty: 'easy',
        playable: true,
        starsMissing: 0,
      ),
      currentWorldId: 1,
      worlds: [
        WordSearchWorldSummary(
          id: 1, order: 1, title: 'El Éxodo', description: null, reference: null, firstNumber: 1, lastNumber: 80,
          levelsCount: 80, completedCount: 74, stars: 189, starsRequired: 0, starsMissing: 0,
          state: WordSearchWorldState.current,
        ),
      ],
      endless: null,
    ),
    fallbackError: '',
    notify: notifyListeners,
  );
}

class FakeCommunity extends _Fake implements HomeCommunityProvider {
  @override
  PrayerRequest? prayer = homePrayer();
  @override
  Testimony? testimony = const Testimony(
    id: 3,
    churchId: 4,
    title: 'Dios abrió la puerta del trabajo',
    content: 'Después de ocho meses de oración, esta semana firmé contrato. Gracias a cada hermano que oró conmigo.',
    category: 'provision',
    encouragementsCount: 8,
    authorName: 'Edinson Balanta',
  );
  @override
  bool get praying => false;
  @override
  bool get encouraging => false;
  @override
  Future<void> load(int memberId) async {}
  @override
  Future<bool> togglePray() async {
    final joins = prayer?.hasPrayed == false;
    prayer = prayer?.copyWith(hasPrayed: joins, prayersCount: joins ? 13 : 12);
    notifyListeners();
    return true;
  }
}

PrayerRequest homePrayer({int id = 5, String visibility = 'public', String status = 'active'}) => PrayerRequest(
  id: id,
  churchId: 4,
  title: 'Por la cirugía de mi mamá este lunes',
  description: 'Les pido que oren por los médicos y por su recuperación. Confiamos en que Dios está con ella.',
  visibility: visibility,
  visibilityLabel: '',
  status: status,
  statusLabel: '',
  prayersCount: 12,
  categoryLabel: 'Salud',
  authorName: 'Marta Lucía Mina',
);

class _Live implements NewsLiveRepository {
  @override
  Stream<NewsLiveEvent> watch() => const Stream.empty();
}

class _Engagement implements NewsEngagementRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

News homeNews(int id, String title, {String? image}) => News(
  id: id,
  title: title,
  content: '<p>Ya puedes separar tu cupo para el 14° Congreso.</p>',
  status: 'published',
  statusLabel: 'Publicada',
  category: 'event',
  authorName: 'Administración IUMEC',
  churchName: 'Guachené',
  imageUrl: image,
  publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
  engagement: const NewsEngagement(likesCount: 25, commentsCount: 9, isLiked: true, likedBy: ['Marta', 'Edinson']),
);

const homeVerse = DailyVerseToday(
  enabled: true,
  source: 'scheduled',
  date: '2026-12-28',
  appConfig: DailyVerseAppConfig(
    engagement: DailyVerseEngagementConfig(reactionsEnabled: true, commentsEnabled: true),
  ),
  engagement: DailyVerseEngagementSummary(reactionsTotal: 6, commentsCount: 2, myReaction: 'love'),
  verse: DailyVerse(
    id: 1,
    verseText: '“El SEÑOR dirige nuestros pasos, entonces, ¿por qué tratar de entender todo lo que pasa?”',
    referenceBook: 'PRO',
    referenceChapter: 20,
    referenceVerses: '24',
    formattedReference: 'Proverbios 20:24',
    bibleVersion: 'NTV',
    themeFont: 'display',
    videoUrl: 'https://example.com/v.mp4',
    memberName: 'Yuseth Lucumi',
    memberChurchName: 'IUMEC Puerto Tejada',
  ),
);

const homeMember = MemberProfile(
  id: 9, firstName: 'Juan', lastName: 'Caicedo', fullName: 'Juan Caicedo', documentNumber: '1', churchId: 4,
);

/// The real home over made-up data. Undo it with `sl.reset()`.
Future<Widget> homeHarness({
  bool visitor = false,
  bool pending = false,
  FakeNewsFeed? news,
  FakeCommunity? community,
  String? image,
}) async {
  final session = FakeMember(visitor ? null : homeMember);
  final repository = FakeAssignmentsRepository();
  if (!visitor && !pending) repository.response = assignmentResponse('accepted');
  final assignments = DailyVerseAssignmentProvider(repository);
  if (!visitor) await assignments.refresh(memberId: 9);
  final engagement = _Engagement();
  sl
    ..registerSingleton<MemberSessionProvider>(session)
    ..registerSingleton<WorshipNextServiceProvider>(FakeNextService())
    ..registerSingleton<MemberBirthdayProvider>(FakeBirthday())
    ..registerSingleton<DailyChallengeProvider>(FakeChallenge(pending: pending))
    ..registerSingleton<WordSearchMapProvider>(FakeWordSearch())
    ..registerSingleton<HomeCommunityProvider>(community ?? FakeCommunity())
    ..registerSingleton(WatchNewsUseCase(_Live()))
    ..registerSingleton(WatchDailyVerseUseCase(FakeVerseLive()))
    ..registerSingleton(
      NewsEngagementProvider(
        SetNewsLikedUseCase(engagement),
        SetNewsSavedUseCase(engagement),
        ShareNewsUseCase(engagement),
      ),
    );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => FakeAuth()),
      ChangeNotifierProvider<MemberSessionProvider>.value(value: session),
      ChangeNotifierProvider<DailyVerseProvider>(create: (_) => FakeVerse(homeVerse)),
      ChangeNotifierProvider.value(value: assignments),
      ChangeNotifierProvider<ChurchesProvider>(create: (_) => FakeChurches()),
      ChangeNotifierProvider<EventsProvider>(create: (_) => FakeEvents()),
      ChangeNotifierProvider<AppConfigProvider>(create: (_) => FakeConfig()),
      ChangeNotifierProvider<NewsProvider>.value(
        value: news ??
            FakeNewsFeed([
              homeNews(1, 'Congreso de Mujeres: inscripciones abiertas', image: image),
              homeNews(2, 'Dios abrió la puerta del trabajo'),
            ]),
      ),
    ],
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 90),
      child: HomeBody(onNavigateToTab: (_) {}, showAdminMetrics: false, onToggleAdminMetrics: () {}),
    ),
  );
}

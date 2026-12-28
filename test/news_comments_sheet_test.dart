import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_comment.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/entities/news_live_event.dart';
import 'package:iumec/domain/repositories/news_engagement_repository.dart';
import 'package:iumec/domain/repositories/news_live_repository.dart';
import 'package:iumec/domain/repositories/news_repository.dart';
import 'package:iumec/domain/usecases/delete_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/get_news_comments_usecase.dart';
import 'package:iumec/domain/usecases/get_news_detail_usecase.dart';
import 'package:iumec/domain/usecases/post_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/set_news_comment_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart';
import 'package:iumec/domain/usecases/share_news_usecase.dart';
import 'package:iumec/domain/usecases/watch_news_usecase.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/providers/news_comments_provider.dart';
import 'package:iumec/presentation/providers/news_engagement_provider.dart';
import 'package:iumec/presentation/widgets/news/news_comments_panel.dart';
import 'package:iumec/presentation/widgets/news/news_detail_body.dart';
import 'package:material_ui/material_ui.dart';

const marta = NewsCommentAuthor(name: 'Marta Mina', initials: 'MM');
const team = NewsCommentAuthor(name: 'Administración IUMEC', initials: 'AI', isStaff: true);

class FakeComments implements NewsEngagementRepository {
  List<NewsComment> items = const [
    NewsComment(
      id: 1,
      body: '¿Hay transporte?',
      author: marta,
      replies: [NewsComment(id: 2, parentId: 1, body: 'Sí, sale un bus.', author: team)],
    ),
  ];
  final posted = <(String, int?)>[];

  @override
  Future<NewsCommentPage> getComments(int newsId, {int page = 1}) async => NewsCommentPage(items: items);

  @override
  Future<NewsComment> postComment(int newsId, {required String body, int? parentId}) async {
    posted.add((body, parentId));
    final mine = NewsComment(id: 9, parentId: parentId, body: body, author: marta, isMine: true);
    items = parentId == null
        ? [mine, ...items]
        : [NewsComment(id: 1, body: '¿Hay transporte?', author: marta, replies: [...items.first.replies, mine])];
    return mine;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeNews implements NewsRepository {
  @override
  Future<News> getNewsDetail({required int id, int? memberId, String? documentNumber}) async => entry(commentsCount: 3);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeLive implements NewsLiveRepository {
  @override
  Stream<NewsLiveEvent> watch() => const Stream.empty();
}

class FakeSession extends ChangeNotifier implements MemberSessionProvider {
  @override
  Null get profile => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

News entry({int commentsCount = 2}) => News(
  id: 1,
  title: 'Congreso de Mujeres',
  content: '<p>Ya puedes separar tu cupo.</p>',
  status: 'published',
  statusLabel: 'Publicada',
  authorName: 'Administración IUMEC',
  engagement: NewsEngagement(commentsCount: commentsCount),
);

void main() {
  late FakeComments comments;
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() {
    comments = FakeComments();
    sl
      ..registerSingleton(
        NewsEngagementProvider(SetNewsLikedUseCase(comments), SetNewsSavedUseCase(comments), ShareNewsUseCase(comments)),
      )
      ..registerFactory(
        () => NewsCommentsProvider(
          GetNewsCommentsUseCase(comments),
          PostNewsCommentUseCase(comments),
          DeleteNewsCommentUseCase(comments),
          SetNewsCommentLikedUseCase(comments),
        ),
      )
      ..registerSingleton(GetNewsDetailUseCase(FakeNews()))
      ..registerSingleton(WatchNewsUseCase(FakeLive()))
      ..registerSingleton<MemberSessionProvider>(FakeSession());
  });
  tearDown(sl.reset);

  Future<void> show(WidgetTester tester, Size size, {bool open = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: LuminaFaithDesignSystem.themeData,
        home: Scaffold(
          body: NewsDetailBody(news: entry(), openComments: open, onRefresh: () async {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('on a phone they open over the news, with the replies folded', (tester) async {
    await show(tester, const Size(390, 844));
    expect(find.byType(NewsCommentsPanel), findsNothing);

    await tester.tap(find.text('Ver los 2 comentarios'));
    await tester.pumpAndSettle();
    expect(find.text('¿Hay transporte?'), findsOneWidget);
    expect(find.text('Sí, sale un bus.'), findsNothing);

    await tester.tap(find.text('Ver 1 respuesta'));
    await tester.pumpAndSettle();
    expect(find.text('Sí, sale un bus.'), findsOneWidget);
    expect(find.text('Ocultar respuestas'), findsOneWidget);

    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.byType(NewsCommentsPanel), findsNothing);
  });

  testWidgets('a reply opens its thread, and the totals are read again', (tester) async {
    await show(tester, const Size(390, 844), open: true);
    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();
    expect(find.text('Respondiendo a Marta Mina'), findsOneWidget);

    await tester.tap(find.text('🙏'));
    await tester.pump();
    await tester.tap(find.byTooltip('Publicar'));
    await tester.pumpAndSettle();
    expect(comments.posted, [('🙏', 1)]);
    expect(find.text('Sí, sale un bus.'), findsOneWidget);
    expect(find.text('Respondiendo a Marta Mina'), findsNothing);
    expect(sl<NewsEngagementProvider>().of(entry()).commentsCount, 3);
  });

  testWidgets('without comments it invites to write the first', (tester) async {
    comments.items = const [];
    await show(tester, const Size(390, 844), open: true);
    expect(find.text('Aún no hay comentarios'), findsOneWidget);
  });

  testWidgets('the box to write stays above the keyboard', (tester) async {
    await show(tester, const Size(390, 700), open: true);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(TextField)).dy, lessThanOrEqualTo(400));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(840, 600), Size(1280, 800)]) {
    testWidgets('at ${size.width.toInt()} px they are beside the news', (tester) async {
      await show(tester, size, open: true);
      expect(find.byType(BottomSheet), findsNothing);
      final panel = tester.getTopLeft(find.byType(NewsCommentsPanel));
      expect(panel.dx, greaterThan(tester.getTopLeft(find.text('Congreso de Mujeres')).dx + 300));
    });
  }
}

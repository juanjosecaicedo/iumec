import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_comment.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/repositories/news_engagement_repository.dart';
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart';
import 'package:iumec/domain/usecases/share_news_usecase.dart';
import 'package:iumec/presentation/providers/news_engagement_provider.dart';
import 'package:iumec/presentation/widgets/news/news_image.dart';
import 'package:iumec/presentation/widgets/news_card.dart';
import 'package:material_ui/material_ui.dart';

class _Repository implements NewsEngagementRepository {
  @override
  Future<NewsEngagement> setLiked(int newsId, {required bool liked}) async =>
      NewsEngagement(likesCount: 25, isLiked: liked, likedBy: const ['Marta Lucía Mina']);

  @override
  Future<NewsEngagement> setSaved(int newsId, {required bool saved}) async => NewsEngagement(isSaved: saved);

  @override
  Future<NewsEngagement> share(int newsId) async => const NewsEngagement();

  @override
  Future<NewsCommentPage> getComments(int newsId, {int page = 1}) => throw UnimplementedError();

  @override
  Future<NewsComment> postComment(int newsId, {required String body, int? parentId}) => throw UnimplementedError();

  @override
  Future<void> deleteComment(int newsId, int commentId) => throw UnimplementedError();

  @override
  Future<NewsComment> setCommentLiked(int newsId, int commentId, {required bool liked}) => throw UnimplementedError();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const news = News(
    id: 1,
    title: 'Congreso de Mujeres: inscripciones abiertas',
    content: '<p>Ya puedes separar tu cupo.</p>',
    status: 'published',
    statusLabel: 'Publicada',
    category: 'event',
    authorName: 'Administración IUMEC',
    churchName: 'Guachené',
    engagement: NewsEngagement(likesCount: 24, commentsCount: 3, likedBy: ['Marta Lucía Mina', 'Edinson Balanta']),
  );

  setUp(() {
    final repository = _Repository();
    sl.registerSingleton(
      NewsEngagementProvider(
        SetNewsLikedUseCase(repository),
        SetNewsSavedUseCase(repository),
        ShareNewsUseCase(repository),
      ),
    );
  });

  tearDown(() => sl.unregister<NewsEngagementProvider>());

  test('a tall poster gets a 4:5 frame and a panorama a 1.91:1 one', () {
    expect(NewsImage.frameFor(1080, 1920), 4 / 5);
    expect(NewsImage.frameFor(1000, 1000), 1);
    expect(NewsImage.frameFor(3000, 1000), 1.91);
    expect(NewsImage.frameFor(0, 0), 4 / 5);
  });

  // Small phone with large text, phone and tablet column.
  for (final (width, textScale) in [(288.0, 1.6), (358.0, 1.0), (640.0, 1.0)]) {
    testWidgets('the card fits in $width px with text at $textScale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: NewsCard(news: news, onTap: () {}, onComment: () {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Congreso de Mujeres: inscripciones abiertas'), findsOneWidget);
      // Saving sits at the right edge: padding and half of its 44 px target.
      expect(tester.getCenter(find.byIcon(Icons.bookmark_border_rounded)).dx, closeTo(width - 6 - 22, 4));

      await tester.ensureVisible(find.byIcon(Icons.bookmark_border_rounded));
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });
  }
}

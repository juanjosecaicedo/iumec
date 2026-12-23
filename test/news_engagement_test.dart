import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/news_comment_model.dart';
import 'package:iumec/data/models/news_model.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_comment.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/repositories/news_engagement_repository.dart';
import 'package:iumec/domain/usecases/delete_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/get_news_comments_usecase.dart';
import 'package:iumec/domain/usecases/post_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/set_news_comment_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart';
import 'package:iumec/domain/usecases/share_news_usecase.dart';
import 'package:iumec/presentation/providers/news_comments_provider.dart';
import 'package:iumec/presentation/providers/news_engagement_provider.dart';

class FakeRepository implements NewsEngagementRepository {
  bool fails = false;
  final List<(String, int?)> posted = [];

  void _check() {
    if (fails) throw const ServerFailure('Sin servicio');
  }

  @override
  Future<NewsEngagement> setLiked(int newsId, {required bool liked}) async {
    _check();
    return NewsEngagement(likesCount: liked ? 6 : 4, isLiked: liked, likedBy: const ['Marta']);
  }

  @override
  Future<NewsEngagement> setSaved(int newsId, {required bool saved}) async {
    _check();
    return NewsEngagement(isSaved: saved);
  }

  @override
  Future<NewsEngagement> share(int newsId) async => const NewsEngagement(sharesCount: 1);

  @override
  Future<NewsCommentPage> getComments(int newsId, {int page = 1}) async => NewsCommentPage(
    items: [NewsComment(id: page, body: 'Hola', author: const NewsCommentAuthor(name: 'Marta'))],
    currentPage: page,
    lastPage: 2,
  );

  @override
  Future<NewsComment> postComment(int newsId, {required String body, int? parentId}) async {
    _check();
    posted.add((body, parentId));
    return NewsComment(id: 9, body: body, author: const NewsCommentAuthor(name: 'Yo'));
  }

  @override
  Future<void> deleteComment(int newsId, int commentId) async => _check();

  @override
  Future<NewsComment> setCommentLiked(int newsId, int commentId, {required bool liked}) async =>
      NewsComment(id: commentId, body: '', author: const NewsCommentAuthor(name: ''), isLiked: liked);
}

void main() {
  late FakeRepository repository;
  const news = News(
    id: 1,
    title: 'Congreso',
    content: '',
    status: 'published',
    statusLabel: 'Publicada',
    engagement: NewsEngagement(likesCount: 4, likedBy: ['Marta']),
  );

  setUp(() => repository = FakeRepository());

  test('reads the reactions, the author and the public link', () {
    final model = NewsModel.fromJson({
      'id': '7',
      'attributes': {
        'title': 'Congreso',
        'author': {'name': 'Pastor Lever', 'avatar': null},
        'comments_enabled': false,
        'public_url': 'https://panel.test/noticias/7',
        'likes_count': 24,
        'comments_count': 3,
        'is_liked': true,
        'is_saved': false,
        'liked_by': ['Marta', 'Edinson'],
      },
    });

    expect(model.authorName, 'Pastor Lever');
    expect(model.commentsEnabled, isFalse);
    expect(model.publicUrl, 'https://panel.test/noticias/7');
    expect(model.engagement.likesCount, 24);
    expect(model.engagement.isLiked, isTrue);
    expect(model.engagement.likedBy, ['Marta', 'Edinson']);
  });

  test('news from an API without reactions still load', () {
    final model = NewsModel.fromJson({
      'id': '7',
      'attributes': {'title': 'Congreso'},
    });

    expect(model.commentsEnabled, isTrue);
    expect(model.engagement.likesCount, 0);
  });

  test('reads a comment with its replies', () {
    final page = NewsCommentPageModel.fromJson({
      'data': [
        {
          'id': 1,
          'body': '¿Hay transporte?',
          'author': {'name': 'Marta Mina', 'initials': 'MM', 'is_staff': false},
          'replies': [
            {
              'id': 2,
              'parent_id': 1,
              'body': 'Sí',
              'author': {'name': 'Admin', 'is_staff': true},
            },
          ],
        },
      ],
      'meta': {'current_page': 1, 'last_page': 1, 'comments_enabled': false},
    });

    expect(page.commentsEnabled, isFalse);
    expect(page.items.single.replies.single.author.isStaff, isTrue);
  });

  group('NewsEngagementProvider', () {
    NewsEngagementProvider create() => NewsEngagementProvider(
      SetNewsLikedUseCase(repository),
      SetNewsSavedUseCase(repository),
      ShareNewsUseCase(repository),
    );

    test('a like shows at once and then takes the total of the server', () async {
      final provider = create();
      final change = provider.toggleLike(news);
      expect(provider.of(news).isLiked, isTrue);
      expect(provider.of(news).likesCount, 5);

      expect(await change, isNull);
      expect(provider.of(news).likesCount, 6);
    });

    test('a like that fails is undone', () async {
      repository.fails = true;
      final provider = create();

      expect(await provider.toggleLike(news), 'Sin servicio');
      expect(provider.of(news).isLiked, isFalse);
      expect(provider.of(news).likesCount, 4);
    });
  });

  group('NewsCommentsProvider', () {
    NewsCommentsProvider create() => NewsCommentsProvider(
      GetNewsCommentsUseCase(repository),
      PostNewsCommentUseCase(repository),
      DeleteNewsCommentUseCase(repository),
      SetNewsCommentLikedUseCase(repository),
    );

    test('loads more pages below the first', () async {
      final provider = create();
      await provider.open(1);
      expect(provider.hasMore, isTrue);
      await provider.loadMore();
      expect(provider.items.map((c) => c.id), [1, 2]);
      expect(provider.hasMore, isFalse);
    });

    test('a reply names the comment it answers, and clears it once sent', () async {
      final provider = create();
      await provider.open(1);
      provider.setReplyTo(provider.items.first);

      expect(await provider.send(' Gracias '), isNull);
      expect(repository.posted, [('Gracias', 1)]);
      expect(provider.replyTo, isNull);
    });

    test('a reply that fails keeps who was being answered', () async {
      final provider = create();
      await provider.open(1);
      provider.setReplyTo(provider.items.first);
      repository.fails = true;

      expect(await provider.send('Gracias'), 'Sin servicio');
      expect(provider.replyTo, isNotNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/news_model.dart';
import 'package:iumec/data/models/news_page_model.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_page.dart';
import 'package:iumec/domain/repositories/news_repository.dart';
import 'package:iumec/domain/usecases/get_news_paged_usecase.dart';
import 'package:iumec/presentation/providers/news_provider.dart';

class MockNewsRepository implements NewsRepository {
  @override
  Future<NewsPage> getNewsPaged({
    int? memberId,
    String? documentNumber,
    int page = 1,
    int perPage = 15,
    String? category,
    String? search,
    String? sortBy,
    String? sortOrder,
    bool saved = false,
  }) async {
    return NewsPage(
      items: [
        const News(
          id: 1,
          title: 'Noticia de prueba',
          content: 'Contenido de la noticia',
          category: 'Anuncios',
          status: 'published',
          statusLabel: 'Publicado',
          churchName: 'Iglesia Central',
        ),
      ],
      currentPage: page,
      lastPage: 2,
      total: 2,
    );
  }

  @override
  Future<News> getNewsDetail({
    required int id,
    int? memberId,
    String? documentNumber,
  }) async {
    return const News(
      id: 1,
      title: 'Noticia de prueba',
      content: 'Contenido de la noticia',
      category: 'Anuncios',
      status: 'published',
      statusLabel: 'Publicado',
      churchName: 'Iglesia Central',
    );
  }
}

void main() {
  group('NewsModel and NewsPageModel JSON Parsing', () {
    test('Correctly parses NewsModel from JSON:API structure', () {
      final json = {
        'id': '10',
        'type': 'news',
        'attributes': {
          'title': 'Gran Conferencia Anual',
          'content': 'Detalles de la conferencia...',
          'category': 'Eventos',
          'status': 'published',
          'status_label': 'Publicado',
          'church_id': 1,
          'published_at': '2026-06-01 09:00:00',
          'church': {'name': 'Sede Principal'},
          'file': {'url': 'https://example.com/image.jpg'},
        },
      };

      final model = NewsModel.fromJson(json);

      expect(model.id, 10);
      expect(model.title, 'Gran Conferencia Anual');
      expect(model.category, 'Eventos');
      expect(model.churchName, 'Sede Principal');
      expect(model.imageUrl, 'https://example.com/image.jpg');
      expect(model.publishedAt, isNotNull);
    });

    test('Correctly parses NewsPageModel with pagination metadata', () {
      final json = {
        'data': [
          {
            'id': '1',
            'type': 'news',
            'attributes': {
              'title': 'Noticia 1',
              'content': 'Contenido 1',
              'status': 'published',
              'status_label': 'Publicado',
            },
          }
        ],
        'meta': {
          'current_page': 1,
          'last_page': 3,
          'total': 45,
        },
      };

      final pageModel = NewsPageModel.fromJson(json);

      expect(pageModel.items.length, 1);
      expect(pageModel.currentPage, 1);
      expect(pageModel.lastPage, 3);
      expect(pageModel.total, 45);
      expect(pageModel.hasMore, isTrue);
    });
  });

  group('NewsProvider and Infinite Scroll', () {
    test('loadFirst and loadMore works properly', () async {
      final repo = MockNewsRepository();
      final useCase = GetNewsPagedUseCase(repo);
      final provider = NewsProvider(useCase);

      expect(provider.items.isEmpty, isTrue);
      expect(provider.loading, isFalse);

      await provider.loadFirst(memberId: 1);

      expect(provider.items.length, 1);
      expect(provider.currentPage, 1);
      expect(provider.lastPage, 2);
      expect(provider.hasMore, isTrue);

      await provider.loadMore(memberId: 1);

      expect(provider.items.length, 2);
      expect(provider.currentPage, 2);
      expect(provider.hasMore, isFalse);
    });
  });
}

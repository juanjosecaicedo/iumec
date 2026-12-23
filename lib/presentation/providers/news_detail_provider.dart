import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/news.dart';
import '../../domain/usecases/get_news_detail_usecase.dart';
import 'safe_notifier_mixin.dart';

@injectable
class NewsDetailProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetNewsDetailUseCase _getNewsDetail;

  NewsDetailProvider(this._getNewsDetail);

  News? _news;
  bool _loading = false;
  String? _error;

  News? get news => _news;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load({
    required int id,
    int? memberId,
    String? documentNumber,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _news = await _getNewsDetail(
        GetNewsDetailParams(
          id: id,
          memberId: memberId,
          documentNumber: documentNumber,
        ),
      );
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar el detalle de la noticia.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

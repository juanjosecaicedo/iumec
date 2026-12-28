import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/usecases/get_news_detail_usecase.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_engagement_provider.dart';

/// Reads the totals of a news entry again, after commenting or deleting, for
/// everywhere it shows. If it fails, the WebSocket or the next load fixes them.
Future<void> refreshNewsTotals(int newsId) async {
  final member = sl<MemberSessionProvider>().profile;
  try {
    final news = await sl<GetNewsDetailUseCase>()(
      GetNewsDetailParams(id: newsId, memberId: member?.id, documentNumber: member?.documentNumber),
    );
    sl<NewsEngagementProvider>().sync(news);
  } on Failure catch (_) {
    // The comment itself was saved: nothing to tell.
  }
}

import '../../domain/entities/news_engagement.dart';
import 'json_readers.dart';

class NewsEngagementModel extends NewsEngagement {
  const NewsEngagementModel({
    super.likesCount,
    super.commentsCount,
    super.sharesCount,
    super.isLiked,
    super.isSaved,
    super.likedBy,
  });

  factory NewsEngagementModel.fromJson(Map<String, dynamic> json) {
    final likedBy = json['liked_by'];
    return NewsEngagementModel(
      likesCount: readInt(json['likes_count']) ?? 0,
      commentsCount: readInt(json['comments_count']) ?? 0,
      sharesCount: readInt(json['shares_count']) ?? 0,
      isLiked: readBool(json['is_liked']),
      isSaved: readBool(json['is_saved']),
      likedBy: likedBy is List ? likedBy.whereType<String>().toList() : const [],
    );
  }
}

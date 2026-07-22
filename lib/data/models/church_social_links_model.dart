import '../../domain/entities/church_social_links.dart';

class ChurchSocialLinksModel extends ChurchSocialLinks {
  const ChurchSocialLinksModel({
    super.websiteUrl,
    super.facebookUrl,
    super.instagramUrl,
    super.tiktokUrl,
    super.youtubeUrl,
  });

  factory ChurchSocialLinksModel.fromJson(Map<String, dynamic> json) {
    return ChurchSocialLinksModel(
      websiteUrl: json['website_url'] as String?,
      facebookUrl: json['facebook_url'] as String?,
      instagramUrl: json['instagram_url'] as String?,
      tiktokUrl: json['tiktok_url'] as String?,
      youtubeUrl: json['youtube_url'] as String?,
    );
  }
}

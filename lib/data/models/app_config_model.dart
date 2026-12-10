import '../../domain/entities/app_config.dart';

class AppConfigModel extends AppConfig {
  const AppConfigModel({
    super.appName,
    super.appLogo,
    super.websiteUrl,
    super.facebookUrl,
    super.instagramUrl,
    super.tiktokUrl,
    super.youtubeUrl,
    super.systemLanguage,
    super.membershipRequireBaptism,
  });

  factory AppConfigModel.fromJson(Map<String, dynamic> json) {
    return AppConfigModel(
      appName: json['app_name'] as String?,
      appLogo: json['app_logo'] as String?,
      websiteUrl: json['website_url'] as String?,
      facebookUrl: json['facebook_url'] as String?,
      instagramUrl: json['instagram_url'] as String?,
      tiktokUrl: json['tiktok_url'] as String?,
      youtubeUrl: json['youtube_url'] as String?,
      systemLanguage: json['system_language'] as String?,
      membershipRequireBaptism:
          json['membership_require_baptism'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'app_name': appName,
      'app_logo': appLogo,
      'website_url': websiteUrl,
      'facebook_url': facebookUrl,
      'instagram_url': instagramUrl,
      'tiktok_url': tiktokUrl,
      'youtube_url': youtubeUrl,
      'system_language': systemLanguage,
      'membership_require_baptism': membershipRequireBaptism,
    };
  }
}

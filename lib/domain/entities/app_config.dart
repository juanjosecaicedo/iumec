class AppConfig {
  final String? appName;
  final String? appLogo;
  final String? websiteUrl;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;
  final String? youtubeUrl;
  final String? systemLanguage;
  final bool membershipRequireBaptism;

  const AppConfig({
    this.appName,
    this.appLogo,
    this.websiteUrl,
    this.facebookUrl,
    this.instagramUrl,
    this.tiktokUrl,
    this.youtubeUrl,
    this.systemLanguage,
    this.membershipRequireBaptism = false,
  });
}

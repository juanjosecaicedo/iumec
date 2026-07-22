class ChurchSocialLinks {
  final String? websiteUrl;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;
  final String? youtubeUrl;

  const ChurchSocialLinks({
    this.websiteUrl,
    this.facebookUrl,
    this.instagramUrl,
    this.tiktokUrl,
    this.youtubeUrl,
  });

  bool get hasAny =>
      websiteUrl != null ||
      facebookUrl != null ||
      instagramUrl != null ||
      tiktokUrl != null ||
      youtubeUrl != null;
}

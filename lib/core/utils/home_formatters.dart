import '../../domain/entities/app_config.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_social_links.dart';
import '../../domain/entities/member_profile.dart';

class HomeSocialUrls {
  final String facebook;
  final String youtube;
  final String instagram;
  final String tiktok;
  final String website;

  const HomeSocialUrls({
    required this.facebook,
    required this.youtube,
    required this.instagram,
    required this.tiktok,
    required this.website,
  });
}

String extractPlainText(String htmlOrText) {
  if (htmlOrText.isEmpty) return '';
  var text = htmlOrText;
  if (text.contains('&amp;lt;') || text.contains('&amp;gt;')) {
    text = text.replaceAll('&amp;', '&');
  }
  text = text
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ');
  text = text.replaceAll(RegExp(r'<[^>]*>'), ' ');
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String memberInitials(MemberProfile member) {
  final f = member.firstName.trim();
  final l = member.lastName.trim();
  if (f.isNotEmpty && l.isNotEmpty) {
    return '${f[0]}${l[0]}'.toUpperCase();
  }
  if (member.fullName.trim().isNotEmpty) {
    final parts = member.fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
  return 'M';
}

String resolveMemberChurchName(int? churchId, List<Church> churches) {
  if (churchId == null) return 'Sede Central';
  final match = churches.where((c) => c.id == churchId.toString()).firstOrNull;
  return match?.name ?? 'Sede Central';
}

HomeSocialUrls resolveSocialUrls(AppConfig? appConfig, List<Church> churches) {
  ChurchSocialLinks? churchSocials;
  for (final c in churches) {
    if (c.socialLinks.hasAny) {
      churchSocials = c.socialLinks;
      break;
    }
  }
  return HomeSocialUrls(
    facebook:
        churchSocials?.facebookUrl ??
        appConfig?.facebookUrl ??
        'https://www.facebook.com/iumec.oficial',
    youtube:
        churchSocials?.youtubeUrl ??
        appConfig?.youtubeUrl ??
        'https://www.youtube.com/@iumecoficial',
    instagram:
        churchSocials?.instagramUrl ??
        appConfig?.instagramUrl ??
        'https://www.instagram.com/iumec.oficial/',
    tiktok:
        churchSocials?.tiktokUrl ??
        appConfig?.tiktokUrl ??
        'https://www.tiktok.com/@iumecoficial',
    website:
        churchSocials?.websiteUrl ??
        appConfig?.websiteUrl ??
        'https://www.iumec.org/',
  );
}


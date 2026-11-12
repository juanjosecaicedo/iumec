import '../../domain/entities/app_config.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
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

String getNextServiceLabel(List<Church> churches, {DateTime? now}) {
  if (churches.isEmpty) return 'Consultando sedes...';

  final current = now ?? DateTime.now();
  final currentWeekday = current.weekday;
  final currentMinutes = current.hour * 60 + current.minute;

  ChurchService? bestService;
  String? bestChurchName;
  int minDiffMinutes = 999999;

  for (final church in churches) {
    for (final service in church.services) {
      final parts = service.startTime.split(':');
      if (parts.length < 2) continue;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      final serviceMinutes = hour * 60 + minute;

      int dayDiff = service.day - currentWeekday;
      if (dayDiff < 0 || (dayDiff == 0 && serviceMinutes <= currentMinutes)) {
        dayDiff += 7;
      }

      final totalDiff = dayDiff * 24 * 60 + (serviceMinutes - currentMinutes);
      if (totalDiff < minDiffMinutes) {
        minDiffMinutes = totalDiff;
        bestService = service;
        bestChurchName = church.name;
      }
    }
  }

  if (bestService == null) return 'Consulta horarios en sedes';

  final parts = bestService.startTime.split(':');
  final hour = int.tryParse(parts[0]) ?? 0;
  final minute = int.tryParse(parts[1]) ?? 0;
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  final displayMinute = minute.toString().padLeft(2, '0');
  final shortDay = switch (bestService.day) {
    1 => 'Lun',
    2 => 'Mar',
    3 => 'Mié',
    4 => 'Jue',
    5 => 'Vie',
    6 => 'Sáb',
    7 => 'Dom',
    _ => 'Día ${bestService.day}',
  };
  final shortChurch = bestChurchName != null
      ? ' (${bestChurchName.replaceAll('IUMEC', '').trim()})'
      : '';
  return '$shortDay $displayHour:$displayMinute $period$shortChurch';
}

String shortMonthLabel(int month) {
  const months = [
    '',
    'ENE',
    'FEB',
    'MAR',
    'ABR',
    'MAY',
    'JUN',
    'JUL',
    'AGO',
    'SEP',
    'OCT',
    'NOV',
    'DIC',
  ];
  return (month >= 1 && month <= 12) ? months[month] : '';
}

String shortWeekdayLabel(int weekday) {
  const days = ['', 'LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
  return (weekday >= 1 && weekday <= 7) ? days[weekday] : '';
}

String formatShortTime(DateTime date) {
  final hour = date.hour;
  final minute = date.minute;
  final period = hour >= 12 ? 'PM' : 'AM';
  final h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m $period';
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


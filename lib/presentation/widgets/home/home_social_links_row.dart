import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/home_formatters.dart';
import 'home_social_icon_button.dart';
import '../../../design_system.dart';

class HomeSocialLinksRow extends StatelessWidget {
  final HomeSocialUrls urls;
  const HomeSocialLinksRow({super.key, required this.urls});

  @override
  Widget build(BuildContext context) {
    final channels = [
      (
        FontAwesomeIcons.facebookF,
        LuminaFaithDesignSystem.textPrimary,
        0.1,
        urls.facebook,
        'Facebook',
      ),
      (
        FontAwesomeIcons.youtube,
        LuminaFaithDesignSystem.textPrimary,
        0.1,
        urls.youtube,
        'YouTube',
      ),
      (
        FontAwesomeIcons.instagram,
        LuminaFaithDesignSystem.textPrimary,
        0.1,
        urls.instagram,
        'Instagram',
      ),
      (FontAwesomeIcons.tiktok, Colors.black87, 0.08, urls.tiktok, 'TikTok'),
      (
        FontAwesomeIcons.globe,
        LuminaFaithDesignSystem.textPrimary,
        0.1,
        urls.website,
        context.tr('Sitio Web'),
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final ch in channels)
          HomeSocialIconButton(
            icon: ch.$1,
            iconColor: ch.$2,
            bgColor: ch.$2.withValues(alpha: ch.$3),
            url: ch.$4,
            tooltip: ch.$5,
          ),
      ],
    );
  }
}

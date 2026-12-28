import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/home_formatters.dart';
import 'home_social_icon_button.dart';

class HomeSocialLinksRow extends StatelessWidget {
  final HomeSocialUrls urls;
  const HomeSocialLinksRow({super.key, required this.urls});

  @override
  Widget build(BuildContext context) {
    final channels = [
      (
        FontAwesomeIcons.facebookF,
        Theme.of(context).colorScheme.onSurface,
        0.1,
        urls.facebook,
        'Facebook',
      ),
      (
        FontAwesomeIcons.youtube,
        Theme.of(context).colorScheme.onSurface,
        0.1,
        urls.youtube,
        'YouTube',
      ),
      (
        FontAwesomeIcons.instagram,
        Theme.of(context).colorScheme.onSurface,
        0.1,
        urls.instagram,
        'Instagram',
      ),
      (
        FontAwesomeIcons.tiktok,
        Theme.of(context).colorScheme.onSurface,
        0.1,
        urls.tiktok,
        'TikTok',
      ),
      (
        FontAwesomeIcons.globe,
        Theme.of(context).colorScheme.onSurface,
        0.1,
        urls.website,
        context.tr('Sitio Web'),
      ),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final ch in channels)
          HomeSocialIconButton(
            icon: ch.$1,
            iconColor: ch.$2,
            bgColor: Theme.of(context).colorScheme.surfaceContainer,
            url: ch.$4,
            tooltip: ch.$5,
          ),
      ],
    );
  }
}

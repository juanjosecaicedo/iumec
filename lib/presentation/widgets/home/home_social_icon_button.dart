import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/utils/url_launcher_util.dart';

class HomeSocialIconButton extends StatelessWidget {
  final FaIconData icon;
  final Color iconColor;
  final Color bgColor;
  final String url;
  final String tooltip;

  const HomeSocialIconButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.url,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          if (url.isNotEmpty) openExternalUrl(url);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: FaIcon(icon, color: iconColor, size: 20)),
        ),
      ),
    );
  }
}

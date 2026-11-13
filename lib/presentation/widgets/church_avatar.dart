import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class ChurchAvatar extends StatelessWidget {
  final String churchName;
  final String? logoUrl;
  final Color backgroundColor;
  final double radius;
  final double fontSize;
  final bool showShadow;

  const ChurchAvatar({
    super.key,
    required this.churchName,
    this.logoUrl,
    required this.backgroundColor,
    this.radius = 24.0,
    this.fontSize = 18.0,
    this.showShadow = true,
  });

  String get _initial =>
      churchName.trim().isNotEmpty ? churchName.trim()[0].toUpperCase() : '?';

  @override
  Widget build(BuildContext context) {
    final double diameter = radius * 2;
    final hasLogo = logoUrl != null && logoUrl!.trim().isNotEmpty;

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: backgroundColor.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: hasLogo
            ? CachedNetworkImage(
                imageUrl: logoUrl!,
                fit: BoxFit.cover,
                width: diameter,
                height: diameter,
                placeholder: (context, url) => Container(
                  color: backgroundColor,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: radius * 0.8,
                    height: radius * 0.8,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => _buildInitials(),
              )
            : _buildInitials(),
      ),
    );
  }

  Widget _buildInitials() {
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

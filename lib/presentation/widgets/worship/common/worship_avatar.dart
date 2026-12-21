import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/cache/avatar_cache_manager.dart';

/// Initials in a circle: neutral by default, or filled with the person's own
/// [color] (chat avatars), with white or black initials, whichever reads better.
/// With [avatarUrl] (the member's photo or pack avatar) the picture shows instead.
class WorshipAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  final String? avatarUrl;

  const WorshipAvatar(this.name, {super.key, this.size = 40, this.color, this.avatarUrl});

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    return (parts.length > 1 ? first + parts.last[0] : first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    if (url == null || url.isEmpty) return _initialsCircle(context);
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        cacheKey: AvatarCacheManager.keyFor(url),
        cacheManager: AvatarCacheManager.instance,
        memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, _) => _initialsCircle(context),
        errorWidget: (context, _, _) => _initialsCircle(context),
      ),
    );
  }

  Widget _initialsCircle(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fill = color ?? cs.surfaceContainer;
    final ink = color == null
        ? cs.onSurface
        : ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.35,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
  }
}

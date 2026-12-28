import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/cache/avatar_cache_manager.dart';
import '../../member_avatar/avatar_ring.dart';

/// Initials in a circle: neutral by default, or filled with the person's own
/// [color] (chat avatars), with white or black initials, whichever reads better.
/// With [avatarUrl] (the member's photo or pack avatar) the picture shows instead.
/// With [ring], a border in the person's [color] goes around it (chats).
class WorshipAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  final String? avatarUrl;
  final bool ring;

  const WorshipAvatar(this.name, {super.key, this.size = 40, this.color, this.avatarUrl, this.ring = false});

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
    if (ring) {
      return AvatarRing(
        size: size,
        color: color ?? Theme.of(context).colorScheme.outlineVariant,
        builder: (inner) => WorshipAvatar(name, size: inner, color: color, avatarUrl: avatarUrl),
      );
    }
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
        // Cached pictures show at once, without fading in again.
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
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

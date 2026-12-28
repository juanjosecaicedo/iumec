import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/cache/avatar_cache_manager.dart';
import '../../../core/utils/color_utils.dart';
import 'avatar_ring.dart';
import 'member_avatar_initials.dart';

/// A member's picture: their photo or pack avatar, else their initials.
/// Use it wherever a member appears so a new picture shows everywhere.
class MemberAvatarView extends StatelessWidget {
  final String name;
  final String? url;
  final double size;
  final Color? background;
  final Color? foreground;

  /// Initials color the member chose (hex); wins over [background]/[foreground].
  final String? color;

  /// Initials to show instead of working them out from [name].
  final String? initials;

  /// A border in this color around the picture (rankings), see [AvatarRing].
  final Color? ringColor;

  const MemberAvatarView({
    super.key,
    required this.name,
    this.url,
    this.size = 40,
    this.background,
    this.foreground,
    this.color,
    this.initials,
    this.ringColor,
  });

  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final ring = ringColor;
    if (ring != null) {
      return AvatarRing(
        size: size,
        color: ring,
        builder: (inner) => MemberAvatarView(
          name: name,
          url: url,
          size: inner,
          background: background,
          foreground: foreground,
          color: color,
          initials: initials,
        ),
      );
    }
    final cs = Theme.of(context).colorScheme;
    final tint = color == null ? null : parseHexColor(color);
    final fallback = MemberAvatarInitials(
      initials: initials ?? initialsOf(name),
      size: size,
      background: tint?.withValues(alpha: 0.18) ?? background ?? cs.onSurface,
      foreground: tint == null ? foreground ?? cs.surface : Color.lerp(tint, cs.onSurface, 0.35)!,
    );
    final link = url;
    return Semantics(
      label: name,
      image: true,
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: link == null || link.isEmpty
              ? fallback
              : CachedNetworkImage(
                  imageUrl: link,
                  cacheKey: AvatarCacheManager.keyFor(link),
                  cacheManager: AvatarCacheManager.instance,
                  memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
                  fit: BoxFit.cover,
                  // Cached pictures show at once, without fading in again.
                  fadeInDuration: Duration.zero,
                  fadeOutDuration: Duration.zero,
                  placeholder: (_, _) => fallback,
                  errorWidget: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

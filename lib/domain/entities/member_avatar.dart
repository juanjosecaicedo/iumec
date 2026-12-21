import 'dart:typed_data';

/// What a member shows as their picture: a photo, an avatar of the pack or
/// their initials (the default).
enum MemberAvatarType {
  photo,
  preset,
  initials;

  static MemberAvatarType parse(String? raw) => switch (raw) {
        'photo' => MemberAvatarType.photo,
        'preset' => MemberAvatarType.preset,
        _ => MemberAvatarType.initials,
      };
}

class MemberAvatar {
  final MemberAvatarType type;
  final String? url;
  final String? preset;

  /// Hex color the member chose for their initials; null shows them in ink.
  final String? color;

  const MemberAvatar({this.type = MemberAvatarType.initials, this.url, this.preset, this.color});

  /// Initials colors the member can pick, as the API's `AppColor` values.
  /// Gray is the neutral one and shows in ink, like a member who chose nothing.
  static const neutralColor = '#6B7280';
  static const initialsColors = [neutralColor, '#10B981', '#3B82F6', '#F59E0B', '#EC4899', '#8B5CF6'];

  static const initials = MemberAvatar();

  bool get hasImage => type != MemberAvatarType.initials && url != null && url!.isNotEmpty;
}

/// One avatar of the pack the member can choose instead of a photo.
class AvatarPreset {
  final String key;
  final String group;
  final String groupLabel;
  final String label;
  final String url;

  const AvatarPreset({
    required this.key,
    required this.group,
    required this.groupLabel,
    required this.label,
    required this.url,
  });
}

/// A photo read into memory, ready to upload.
class AvatarPhoto {
  final Uint8List bytes;
  final String name;

  const AvatarPhoto({required this.bytes, required this.name});
}

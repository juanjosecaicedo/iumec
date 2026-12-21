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

  const MemberAvatar({this.type = MemberAvatarType.initials, this.url, this.preset});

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

import '../../domain/entities/member_avatar.dart';

class MemberAvatarModel extends MemberAvatar {
  const MemberAvatarModel({super.type, super.url, super.preset, super.color});

  /// Reads `avatar_type`, `avatar_url` and `avatar_preset` from a member's attributes.
  factory MemberAvatarModel.fromAttributes(Map<String, dynamic> attrs) {
    final type = MemberAvatarType.parse(attrs['avatar_type'] as String?);
    // Only a color the member picked on purpose; every member has a default one.
    final picked = type == MemberAvatarType.initials && attrs['avatar_updated_at'] != null;
    final color = attrs['color'] as String?;
    return MemberAvatarModel(
      type: type,
      url: attrs['avatar_url'] as String?,
      preset: attrs['avatar_preset'] as String?,
      color: picked && color != MemberAvatar.neutralColor ? color : null,
    );
  }
}

class AvatarPresetModel extends AvatarPreset {
  const AvatarPresetModel({
    required super.key,
    required super.group,
    required super.groupLabel,
    required super.label,
    required super.url,
  });

  factory AvatarPresetModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return AvatarPresetModel(
      key: attrs['key'] as String,
      group: attrs['group'] as String? ?? '',
      groupLabel: attrs['group_label'] as String? ?? '',
      label: attrs['label'] as String? ?? '',
      url: attrs['url'] as String,
    );
  }
}

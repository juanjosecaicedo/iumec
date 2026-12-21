import '../../../domain/entities/member_avatar.dart';

/// What the member has picked in "Cambiar avatar" so far: one pack avatar,
/// an initials color or a cropped photo. Picking one clears the others.
class AvatarSelection {
  final String? preset;
  final String? presetUrl;
  final String? initialsColor;
  final AvatarPhoto? photo;

  const AvatarSelection({this.preset, this.presetUrl, this.initialsColor, this.photo});

  factory AvatarSelection.from(MemberAvatar current) => switch (current.type) {
        MemberAvatarType.preset => AvatarSelection(preset: current.preset, presetUrl: current.url),
        MemberAvatarType.initials when current.color != null => AvatarSelection(initialsColor: current.color),
        _ => const AvatarSelection(),
      };

  AvatarSelection withPreset(AvatarPreset p) => AvatarSelection(preset: p.key, presetUrl: p.url, photo: photo);

  AvatarSelection withInitials(String color) => AvatarSelection(initialsColor: color, photo: photo);

  AvatarSelection withPhoto(AvatarPhoto p) => AvatarSelection(preset: preset, presetUrl: presetUrl, initialsColor: initialsColor, photo: p);

  /// Whether the pack tab holds something other than what the member has now.
  bool changedFrom(MemberAvatar current) {
    if (initialsColor != null) {
      return current.type != MemberAvatarType.initials || (current.color ?? MemberAvatar.neutralColor) != initialsColor;
    }
    return preset != null && (current.type != MemberAvatarType.preset || preset != current.preset);
  }

  /// The initials color to preview; the neutral one shows in ink.
  String? get previewColor => initialsColor == MemberAvatar.neutralColor ? null : initialsColor;
}

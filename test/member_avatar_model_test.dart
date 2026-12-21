import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/member_avatar_model.dart';
import 'package:iumec/domain/entities/member_avatar.dart';

void main() {
  group('MemberAvatarModel.fromAttributes', () {
    test('reads a pack avatar', () {
      final avatar = MemberAvatarModel.fromAttributes({
        'avatar_type': 'preset',
        'avatar_url': 'https://api.test/avatars/presets/paloma.png',
        'avatar_preset': 'paloma',
      });

      expect(avatar.type, MemberAvatarType.preset);
      expect(avatar.preset, 'paloma');
      expect(avatar.hasImage, isTrue);
    });

    test('falls back to initials when the API sends nothing', () {
      final avatar = MemberAvatarModel.fromAttributes(const {});

      expect(avatar.type, MemberAvatarType.initials);
      expect(avatar.hasImage, isFalse);
    });
  });

  test('keeps an initials color only when the member picked it', () {
    final picked = MemberAvatarModel.fromAttributes({
      'avatar_type': 'initials',
      'avatar_updated_at': '2026-12-21T12:00:00-05:00',
      'color': '#10B981',
    });
    final defaulted = MemberAvatarModel.fromAttributes({'avatar_type': 'initials', 'color': '#3B82F6'});
    final neutral = MemberAvatarModel.fromAttributes({
      'avatar_type': 'initials',
      'avatar_updated_at': '2026-12-21T12:00:00-05:00',
      'color': MemberAvatar.neutralColor,
    });

    expect(picked.color, '#10B981');
    expect(defaulted.color, isNull);
    expect(neutral.color, isNull);
  });

  test('AvatarPresetModel reads a JSON:API item', () {
    final preset = AvatarPresetModel.fromJson({
      'id': 'leon',
      'type': 'avatar_presets',
      'attributes': {
        'key': 'leon',
        'group': 'nature',
        'group_label': 'Naturaleza y fe',
        'label': 'León',
        'url': 'https://api.test/avatars/presets/leon.png',
      },
    });

    expect(preset.key, 'leon');
    expect(preset.groupLabel, 'Naturaleza y fe');
  });
}

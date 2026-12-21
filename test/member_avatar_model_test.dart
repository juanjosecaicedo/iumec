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

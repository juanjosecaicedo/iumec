import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/member_avatar.dart';
import 'package:iumec/domain/repositories/member_avatar_cache.dart';
import 'package:iumec/domain/repositories/member_avatar_repository.dart';
import 'package:iumec/domain/usecases/remove_member_avatar_usecase.dart';
import 'package:iumec/domain/usecases/upload_avatar_photo_usecase.dart';

class _FakeCache implements MemberAvatarCache {
  final calls = <Map<String, Object?>>[];

  @override
  Future<void> replace({String? previousUrl, String? currentUrl, Uint8List? bytes}) async =>
      calls.add({'previous': previousUrl, 'current': currentUrl, 'bytes': bytes});

  @override
  Future<void> warm(Iterable<String> urls) async {}
}

class _FakeRepository implements MemberAvatarRepository {
  @override
  Future<MemberAvatar> uploadPhoto({required int memberId, required AvatarPhoto photo}) async =>
      const MemberAvatar(type: MemberAvatarType.photo, url: 'https://api.test/storage/avatars/members/9/new.png');

  @override
  Future<MemberAvatar> remove({required int memberId}) async => const MemberAvatar();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('an uploaded photo replaces the old one in the cache with its own bytes', () async {
    final cache = _FakeCache();
    final photo = AvatarPhoto(bytes: Uint8List.fromList([1, 2, 3]), name: 'avatar.png');

    await UploadAvatarPhotoUseCase(_FakeRepository(), cache)(
      memberId: 9,
      photo: photo,
      previousUrl: 'https://api.test/storage/avatars/members/9/old.png',
    );

    expect(cache.calls.single['previous'], 'https://api.test/storage/avatars/members/9/old.png');
    expect(cache.calls.single['current'], 'https://api.test/storage/avatars/members/9/new.png');
    expect(cache.calls.single['bytes'], photo.bytes);
  });

  test('removing the picture drops it from the cache', () async {
    final cache = _FakeCache();

    await RemoveMemberAvatarUseCase(_FakeRepository(), cache)(memberId: 9, previousUrl: 'https://api.test/old.png');

    expect(cache.calls.single['previous'], 'https://api.test/old.png');
    expect(cache.calls.single['current'], isNull);
  });
}

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../models/member_avatar_model.dart';
import 'member_api_client.dart';

/// The member's picture: the avatar pack, choosing one, uploading a photo.
@lazySingleton
class MemberAvatarRemoteDataSource {
  final MemberApiClient _api;
  MemberAvatarRemoteDataSource(http.Client client) : _api = MemberApiClient(client);

  Future<List<AvatarPresetModel>> getPresets() async {
    final body = await _api.getPublic('avatar-presets');
    final items = body['data'] is List ? body['data'] as List : const [];
    return items.whereType<Map<String, dynamic>>().map(AvatarPresetModel.fromJson).toList();
  }

  Future<MemberAvatarModel> choosePreset({required int memberId, required String preset}) async {
    final body = await _api.put('/profile/avatar', {
      'member_id': memberId,
      'avatar_type': 'preset',
      'avatar_preset': preset,
    });
    return _avatar(body);
  }

  Future<MemberAvatarModel> chooseInitials({required int memberId, required String color}) async {
    final body = await _api.put('/profile/avatar', {
      'member_id': memberId,
      'avatar_type': 'initials',
      'color': color,
    });
    return _avatar(body);
  }

  Future<MemberAvatarModel> uploadPhoto({required int memberId, required AvatarPhoto photo}) async {
    final body = await _api.upload(
      '/profile/avatar/photo',
      field: 'photo',
      bytes: photo.bytes,
      filename: photo.name,
      fields: {'member_id': '$memberId'},
    );
    return _avatar(body);
  }

  Future<MemberAvatarModel> remove({required int memberId}) async {
    final body = await _api.delete('/profile/avatar?member_id=$memberId');
    return _avatar(body);
  }

  MemberAvatarModel _avatar(Map<String, dynamic> body) {
    final data = MemberApiClient.data(body);
    final attrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    return MemberAvatarModel.fromAttributes(attrs);
  }
}

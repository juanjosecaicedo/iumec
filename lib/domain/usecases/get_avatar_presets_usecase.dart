import 'dart:async';
import 'package:injectable/injectable.dart';
import '../entities/member_avatar.dart';
import '../repositories/member_avatar_cache.dart';
import '../repositories/member_avatar_repository.dart';

@lazySingleton
class GetAvatarPresetsUseCase {
  final MemberAvatarRepository _repository;
  final MemberAvatarCache _cache;
  const GetAvatarPresetsUseCase(this._repository, this._cache);

  /// The pack, whose images start downloading into the cache in the
  /// background so the grid shows them at once next time.
  Future<List<AvatarPreset>> call() async {
    final presets = await _repository.getPresets();
    unawaited(_cache.warm(presets.map((p) => p.url)));
    return presets;
  }
}

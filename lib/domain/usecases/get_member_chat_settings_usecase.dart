import 'package:injectable/injectable.dart';
import '../entities/member_chat_settings.dart';
import '../repositories/member_chat_repository.dart';

@lazySingleton
class GetMemberChatSettingsUseCase {
  final MemberChatRepository _repository;
  const GetMemberChatSettingsUseCase(this._repository);

  Future<MemberChatSettings> call() => _repository.getSettings();
}

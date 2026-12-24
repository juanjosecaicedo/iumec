import 'package:injectable/injectable.dart';
import '../entities/chat_member_profile.dart';
import '../repositories/chat_extras_repository.dart';

@lazySingleton
class GetChatMemberProfileUseCase {
  final ChatExtrasRepository _repository;
  const GetChatMemberProfileUseCase(this._repository);

  Future<ChatMemberProfile> call(int conversationId, int memberId) =>
      _repository.getProfile(conversationId, memberId);
}

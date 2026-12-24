import 'package:injectable/injectable.dart';
import '../entities/chat_sticker.dart';
import '../repositories/chat_extras_repository.dart';

@lazySingleton
class GetChatStickersUseCase {
  final ChatExtrasRepository _repository;
  const GetChatStickersUseCase(this._repository);

  Future<List<ChatStickerPack>> call() => _repository.getStickers();
}

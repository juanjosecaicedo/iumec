import '../../../../core/di/injection.dart';
import '../../../../domain/entities/member_chat_settings.dart';
import '../../../../domain/usecases/get_member_chat_settings_usecase.dart';

/// What the system lets members start; null where it cannot be read.
Future<MemberChatSettings?> loadMemberChatSettings() async {
  if (!sl.isRegistered<GetMemberChatSettingsUseCase>()) return null;
  try {
    return await sl<GetMemberChatSettingsUseCase>()();
  } catch (_) {
    return null;
  }
}

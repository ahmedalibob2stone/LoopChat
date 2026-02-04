
import 'authanticate_usecase.dart';
import 'lock_chat_usecase.dart';

class AuthenticateAndLockChatUseCase {
  final AuthenticateUseCase authenticateUseCase;
  final LockChatUseCase lockChatUseCase;
  AuthenticateAndLockChatUseCase({
    required this.authenticateUseCase,
    required this.lockChatUseCase,
  });
  Future<void> call(String chatId) async {
    final verified = await authenticateUseCase.call();
    if (!verified) throw Exception('Authentication failed');
    await lockChatUseCase.call(chatId);
  }
}
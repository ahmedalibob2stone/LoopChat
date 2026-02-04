import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class ClearMessagesUseCase {
  final BlockUserRepository repository;
  final AuthUserRepository authRepository;

  ClearMessagesUseCase(this.repository,this.authRepository);

  Future<void> call({
    required String chatId,
  }) {
    final currentUserId = authRepository.getCurrentUserId();
    if (currentUserId == null) {
      throw Exception('User not logged in');
    }

    return repository.clearMessages(
      currentUserId: currentUserId,
      chatId: chatId,
    );
  }
}

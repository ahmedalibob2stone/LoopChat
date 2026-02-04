

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class UnblockUserUseCase {
  final BlockUserRepository repository;
  final AuthUserRepository authRepository;

  UnblockUserUseCase(this.repository,this.authRepository);

  Future<void> call({
    required String blockedUserId,
    String? blockedId,

  }) async {
    final currentUserId = authRepository.getCurrentUserId();

    if (currentUserId == null) {
      throw Exception('User not logged in');
    }
    return repository.unblockUser(currentUserId: currentUserId, blockedUserId:
    blockedUserId, blockedId: blockedId!,
    );

  }
}

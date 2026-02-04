import 'package:uuid/uuid.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class BlockUserUseCase {
  final BlockUserRepository repository;
  final AuthUserRepository authRepository;

  BlockUserUseCase(this.repository,this.authRepository);

  Future<String> execute({required String blockedUserId,}) async {
    final currentUserId = authRepository.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');


    final blockedId =  await repository.blockUser(
      currentUserId: currentUserId,
      blockedUserId: blockedUserId,
    //  blockedId: blockedId,
    );

    await repository.clearMessages(
      currentUserId: currentUserId,
      chatId: blockedUserId,
    );

    return blockedId;
  }
}

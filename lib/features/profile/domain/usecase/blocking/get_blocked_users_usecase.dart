import 'package:firebase_auth/firebase_auth.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class GetBlockedUsersUseCase {
  final BlockUserRepository blockRepository;
  final AuthUserRepository authRepository;
  GetBlockedUsersUseCase({
    required this.blockRepository,
    required this.authRepository,
  });

  Future<List<UserEntity>> execute() async {
    final uid = authRepository.getCurrentUserId();
    if (uid == null) throw Exception('User not logged in');
    return await blockRepository.getBlockedUsers(
      currentUserId: uid,
    );
  }
}

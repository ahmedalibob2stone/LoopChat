import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class IsBlockedMeUsersUseCase {
  final BlockUserRepository repository;
  final AuthUserRepository authRepository;

  IsBlockedMeUsersUseCase(this.repository, this.authRepository);

  Stream<bool> isBlockedMeStream(String otherUserId) {
    final currentUserId = authRepository.getCurrentUserId();
    if (currentUserId == null) return Stream.value(false);
    return repository.isBlockedMeStream(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
    );
  }
}

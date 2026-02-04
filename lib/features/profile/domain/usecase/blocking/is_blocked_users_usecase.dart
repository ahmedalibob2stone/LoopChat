import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/block/block_user_repository.dart';

class IsBlockedUsersUseCase {
  final BlockUserRepository repository;
  final AuthUserRepository authRepository;

  IsBlockedUsersUseCase(this.repository,this.authRepository);
  Future<Map<String, bool>> isBlocked({
    required String otherUserId,
  }) async {
    try {
      final currentUserId = authRepository.getCurrentUserId();

      if (currentUserId == null) {
        throw Exception('User not logged in');
      }
      final result = await repository.isBlocked(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      );
      return result; // ✅ مهم جدًا
    } catch (e) {
      print('❌ Error in isBlocked usecase: $e');
      return {'iBlocked': false, 'heBlocked': false};
    }
  }
}

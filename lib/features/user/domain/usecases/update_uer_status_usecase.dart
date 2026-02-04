import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class UpdateUserStatusUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

  UpdateUserStatusUseCase(this.repository,this.auth);

  Future<void> call(String statu) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');
    return repository.updateUserStatus(currentUserId,statu);
  }
}

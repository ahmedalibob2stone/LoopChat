import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class UpdateUserNameUseCase{
  final IUserRepository repository;
  final AuthUserRepository auth;

  UpdateUserNameUseCase(this.repository,this.auth);

  Future<void> call(String name) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');
    return repository.updateUserName(currentUserId,name);
  }
}

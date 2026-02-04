import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class AddUserStatusUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

  AddUserStatusUseCase(this.repository,this.auth);

  Future<void> call(String statu) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');
    return repository.addUserStatus(statu,currentUserId);
  }
}

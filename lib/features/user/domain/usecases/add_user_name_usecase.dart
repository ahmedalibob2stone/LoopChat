import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class AddUserNameUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

 AddUserNameUseCase(this.repository,this.auth);

  Future<void> call(String name) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');
    return repository.addUserName(name,currentUserId);
  }
}

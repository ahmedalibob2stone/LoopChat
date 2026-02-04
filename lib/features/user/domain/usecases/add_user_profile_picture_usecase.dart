import 'dart:io';
import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class AddProfileImageUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

  AddProfileImageUseCase(this.repository,this.auth);

  Future<void> call(File file) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');


    return repository.addUserProfilePicture(file,currentUserId);
  }
}

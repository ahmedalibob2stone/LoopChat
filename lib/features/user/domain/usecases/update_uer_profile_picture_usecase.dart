import 'dart:io';
import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/interface_user_repository.dart';

class UpdateProfileImageUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

  UpdateProfileImageUseCase(this.repository,this.auth);

  Future<void> call(File file) {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) throw Exception('User not logged in');


    return repository.updateUserProfilePicture(currentUserId,file);
  }
}

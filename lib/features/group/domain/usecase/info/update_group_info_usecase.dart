import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/group_repository.dart';



class UpdateGroupInfoUseCase {
  final IGroupRepository repository;
  final AuthUserRepository authRepository;

  UpdateGroupInfoUseCase(this.repository,this.authRepository);

  Future<void> execute({
    required String groupId,
    String? newName,
    File? newProfileImage,
  }) {
    final currentUserId = authRepository.getCurrentUserId();
    if (currentUserId == null) {
      throw Exception('User not logged in');
    }

    return repository.updateGroupNameAndImage(
      groupId: groupId,
      newName: newName,
      newProfileImage: newProfileImage, currentUserId: currentUserId,
    );
  }
}

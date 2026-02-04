import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/group_repository.dart';


class CreateGroupUseCase {
  final IGroupRepository repository;
  final AuthUserRepository authRepository;

  CreateGroupUseCase(this.repository,this.authRepository);

  Future<void> execute({
    required String name,
    required File profile,
    required List<UserEntity> selectedContacts,


  }) {
    const currentUserCountry = 'YE';
    final currentUserId = authRepository.getCurrentUserId();
    if (currentUserId == null) {
      throw Exception('User not logged in');
    }

    return repository.createGroup(name: name, profile: profile, selectedContacts: selectedContacts,
        curentUserUid:currentUserId,
        currentUserCountry: currentUserCountry

    );
  }
}

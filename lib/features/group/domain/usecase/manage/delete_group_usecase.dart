import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/group_repository.dart';
class DeleteGroupUseCase {
  final IGroupRepository repository;

  DeleteGroupUseCase(this.repository);

  Future<void> execute(String groupId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.deleteProfileGroup(groupId);
    return repository.deleteGroup(groupId,currentUserId);
  }
}


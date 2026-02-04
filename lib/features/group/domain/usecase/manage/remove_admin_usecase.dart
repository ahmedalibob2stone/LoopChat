
import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/group_repository.dart';

class RemoveAdminUseCase {
  final IGroupRepository repository;

  RemoveAdminUseCase(this.repository);

  Future<void> execute({
    required String groupId,
    required String adminUid,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.removeAdmin(groupId, adminUid,currentUserId);
  }
}
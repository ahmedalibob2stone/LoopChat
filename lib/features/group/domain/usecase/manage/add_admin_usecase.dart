
import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/group_repository.dart';

class AddAdminUseCase {
  final IGroupRepository repository;

  AddAdminUseCase(this.repository);

  Future<void> execute({
    required String groupId,
    required String adminUid,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.addAdmin(groupId, adminUid,currentUserId);
  }
}



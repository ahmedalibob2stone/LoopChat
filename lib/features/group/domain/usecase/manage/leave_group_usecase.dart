
import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/group_repository.dart';

class LeaveGroupUseCase {
  final IGroupRepository repository;

  LeaveGroupUseCase(this.repository);

  Future<void> execute(String groupId) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.leaveGroup(groupId,currentUserId);
  }
}

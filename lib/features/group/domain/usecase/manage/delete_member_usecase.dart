
import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/group_repository.dart';

  class DeleteMemberFromGroupUseCase {
    final IGroupRepository repository;

    DeleteMemberFromGroupUseCase(this.repository);

    Future<void> execute({
      required String groupId,
      required String memberId,
    }) {
      final currentUserId = FirebaseAuth.instance.currentUser!.uid;

      return repository.deleteMemberFromGroup(groupId: groupId, memberId: memberId,
          currentUserId: currentUserId);
    }
  }

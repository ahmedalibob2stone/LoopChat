



import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../group/domain/entities/group_entity.dart';
import '../../../repository/contact/group/chat_group_contact_repository.dart';

class GetArchivedGroupsUseCase {
  final ChatGroupContactRepository repository;

  GetArchivedGroupsUseCase(this.repository);

  Stream<List<GroupEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.getArchivedGroups(currentUserId);
  }
}

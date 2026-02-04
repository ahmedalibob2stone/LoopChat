import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../group/domain/entities/group_entity.dart';
import '../../../repository/contact/group/chat_group_contact_repository.dart';

class GetChatGroupsUseCase {
  final ChatGroupContactRepository repository;

  GetChatGroupsUseCase(this.repository);

  Stream<List<GroupEntity>> call() {
    return repository.getChatGroups().map((groups) {
      final currentUserId = FirebaseAuth.instance.currentUser!.uid;
      return groups.where((g) => !g.archivedUsers.contains(currentUserId)).toList();
    });
  }
}


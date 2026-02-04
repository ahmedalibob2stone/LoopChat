
import 'package:firebase_auth/firebase_auth.dart';

import '../../../repository/contact/group/chat_group_contact_repository.dart';

class ArchiveGroupChatUseCase {
  final ChatGroupContactRepository repository;

  ArchiveGroupChatUseCase(this.repository);

  Future<void> call({required String groupId}) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    return repository.archiveGroupChat(groupId: groupId, userId: currentUserId);
  }
}

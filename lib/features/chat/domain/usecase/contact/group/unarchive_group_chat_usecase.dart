import 'package:firebase_auth/firebase_auth.dart';

import '../../../repository/contact/group/chat_group_contact_repository.dart';

class UnarchiveGroupChatUseCase {
  final ChatGroupContactRepository repository;

  UnarchiveGroupChatUseCase(this.repository);

  Future<void> call({required String groupId}) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    return repository.unarchiveGroupChat(groupId: groupId, userId: currentUserId);
  }
}






import 'package:firebase_auth/firebase_auth.dart';
import '../../../repository/contact/group/chat_group_contact_repository.dart';


class DeleteGroupChatMessagesUseCase {
  final ChatGroupContactRepository repository;

  DeleteGroupChatMessagesUseCase(this.repository);

  Future<void> execute({required String groupId}) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return await repository.deleteGroupChatMessages(groupId: groupId, currentUserId:currentUserId);
  }
}

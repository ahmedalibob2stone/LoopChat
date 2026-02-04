
import '../../../repository/contact/group/chat_group_contact_repository.dart';

class OpenGroupChatUseCase {
  final ChatGroupContactRepository repository;

  OpenGroupChatUseCase(this.repository);

  Future<void> execute(String groupId) async {
    await repository.openGroupChat(groupId);
  }
}

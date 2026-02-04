import '../../../entities/contact/contact_entities.dart';
import '../../../repository/contact/user/chat_user_contact_repository.dart';


class GetChatContactsUseCase {
  final ChatUserContactRepository repository;

  GetChatContactsUseCase({required this.repository});

  Stream<List<ChatContactEntity>> call({required String userId}) {
    return repository.getChatContacts(userId: userId);
  }
}

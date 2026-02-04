




import '../../../entities/contact/contact_entities.dart';

abstract class ChatUserContactRepository {
  Stream<List<ChatContactEntity>> searchContact({required String searchName,required String currentUserUid});
  Future<void> archiveChat({required String chatId,required String currentUserUid});
  Stream<List<ChatContactEntity>> getUnarchivedChats(String currentUserUid);
  Stream<List<ChatContactEntity>> getArchivedChats(String currentUserUid);
  Future<void> unarchiveChat(String chatId,String currentUserUid);
  Future<void> deleteChat({required String receiverId,required String currentUserUid});

  Stream<List<ChatContactEntity>> getChatContacts({required String userId});
  Future<void> markMessagesAsSeen({
    required String currentUserId,
    required String chatId,
  });
}



import '../../../../domain/entities/contact/contact_entities.dart';
import '../../../../domain/repository/contact/user/chat_user_contact_repository.dart';
import '../../../datasorce/contact/user/chat_user_contact_remote_datasource.dart';
import '../../../model/contact/chat_contact.dart';

class ChatUserContactRepositoryImpl implements ChatUserContactRepository {
  final ChatUserContactRemoteDataSource remoteDataSource;

  ChatUserContactRepositoryImpl({
    required this.remoteDataSource,
  });
  @override
  Stream<List<ChatContactEntity>> getChatContacts({required String userId}) {
    return remoteDataSource.getDateChatContacts(userId: userId)
        .map((chatModels) =>
        chatModels.map<ChatContactEntity>((model) => ChatContactEntity(
          name: model.name,
          prof: model.prof,
          contactId: model.contactId,
          time: model.time,
          lastMessage: model.lastMessage,
          isOnline: model.isOnline,
          unreadMessageCount: model.unreadMessageCount,
          receiverId: model.receiverId,
          isSeen: model.isSeen,
          isArchived: model.isArchived, isLooked:false,
        )).toList()
    );
  }

  @override
  Stream<List<ChatContactEntity>> searchContact({required String searchName,required String currentUserUid}) {
    return remoteDataSource.searchContact(searchName: searchName, currentUserUid: currentUserUid);
  }
  @override
  Future<void> archiveChat({required String chatId,required String currentUserUid}) async {
    return remoteDataSource.archiveChat( chatId:chatId, currentUserUid: currentUserUid);
  }
  @override
  Stream<List<ChatContactModel>> getUnarchivedChats(String currentUserUid) {
    return remoteDataSource.getUnarchivedChats(currentUserUid);
  }
  @override
  Stream<List<ChatContactModel>> getArchivedChats(String currentUserUid)  {
    return remoteDataSource.getArchivedChats(currentUserUid);
  }
  @override
  Future<void> unarchiveChat(String chatId,String currentUserUid) async{
    return remoteDataSource.unarchiveChat(chatId,currentUserUid);
  }
  @override
  Future<void> deleteChat({required String receiverId,required String currentUserUid})
  async{
    return remoteDataSource.deleteChat(receiverId: receiverId,currentUserUid: currentUserUid);}

  @override
  Future<void> markMessagesAsSeen({
    required String currentUserId,
    required String chatId,
  }) {
    return remoteDataSource.markMessagesAsSeen(
      currentUserId: currentUserId,
      reciveUserId: chatId,
    );
  }
  }

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../../user/data/user_model/user_model.dart';
import '../../../model/contact/chat_contact.dart';





class ChatUserContactRemoteDataSource  {
  final FirebaseFirestore fire;


  ChatUserContactRemoteDataSource ({
    required this.fire,

  });

  Stream<List<ChatContactModel>> getDateChatContacts({required String userId}) {
    return fire
        .collection('users')
        .doc(userId)
        .collection('chats')
        .snapshots()
        .asyncMap((event) async {
      List<ChatContactModel> contactData = [];
      for (var doc in event.docs) {
        var chat = ChatContactModel.fromMap(doc.data());

        var userDataDoc = await fire.collection('users').doc(chat.contactId).get();
        if (!userDataDoc.exists) continue;

        var user = UserModel.fromMap(userDataDoc.data()!);

        var unreadMessagesQuery = await fire
            .collection('users')
            .doc(userId)
            .collection('chats')
            .doc(chat.contactId)
            .collection('messages')
            .where('isSeen', isEqualTo: false).where('senderId', isNotEqualTo: userId)
            .get();

        int unreadMessageCount = unreadMessagesQuery.docs.length;

        if (unreadMessageCount == 0) {
          await fire
              .collection('users')
              .doc(userId)
              .collection('chats')
              .doc(chat.contactId)
              .update({'unreadMessageCount': 0});
        }

        contactData.add(ChatContactModel(
          name: user.name,
          prof: user.profile,
          contactId: chat.contactId,
          time: chat.time,
          lastMessage: chat.lastMessage,

          unreadMessageCount: unreadMessageCount,
          receiverId: chat.receiverId,
          isSeen: unreadMessageCount == 0,  isArchived: false, isOnline: chat.isOnline, isLooked:false,
        ));
      }
      return contactData;
    });
  }




  Stream<List<ChatContactModel>> searchContact({required String searchName,required String currentUserUid}) {
    return fire.collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .snapshots()
        .map((snapshot) {
      final lowerQuery = searchName.toLowerCase();
      return snapshot.docs
          .map((doc) => ChatContactModel.fromMap(doc.data()))
          .where((chat) => chat.name.toLowerCase().contains(lowerQuery))
          .toList();
    });
  }

  Future<void> archiveChat({required String chatId,required String currentUserUid}) async {
    await fire
        .collection('users')
        .doc( currentUserUid)
        .collection('chats')
        .doc(chatId)
        .update({'isArchived': true});
  }

  Stream<List<ChatContactModel>> getUnarchivedChats( String currentUserUid) {
    return fire
        .collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .where('isArchived', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.map((e) => ChatContactModel.fromMap(e.data())).toList());
  }
  Stream<List<ChatContactModel>> getArchivedChats(String currentUserUid) {
    return fire
        .collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .where('isArchived', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((e) => ChatContactModel.fromMap(e.data())).toList());
  }
  Future<void> unarchiveChat(String chatId,String currentUserUid) async {
    await fire
        .collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .doc(chatId)
        .update({'isArchived': false});
  }
  Future<void> deleteChat({required String receiverId,required String currentUserUid}) async {
    try {
      final messagesCollection = fire
          .collection('users')
          .doc(currentUserUid)
          .collection('chats')
          .doc(receiverId)
          .collection('messages');

      // حذف كل الرسائل
      final messages = await messagesCollection.get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // حذف المستند الرئيسي للمحادثة
      await fire
          .collection('users')
          .doc(currentUserUid)
          .collection('chats')
          .doc(receiverId)
          .delete();

    } catch (e) {
      print("Error deleting chat: $e");
      rethrow;
    }
  }

  Future<void> markMessagesAsSeen({
    required String currentUserId,
    required String reciveUserId,
  }) async {
    try {
      final userChatDoc = fire.collection('users')
          .doc(reciveUserId)
          .collection('chats')
          .doc(currentUserId);

      final messagesQuery = await userChatDoc
          .collection('messages')
          .where('isSeen', isEqualTo: false)
          .get();

      final batch = fire.batch();

      for (var doc in messagesQuery.docs) {
        batch.update(doc.reference, {'isSeen': true});
      }

      batch.update(userChatDoc, {
        'unreadMessageCount': 0,
        'isSeen': true,
      });
      await batch.commit();
    } catch (e) {
      print(' Error in markMessagesAsSeen: $e');
    }
  }
}

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/services/firebase_storage_repository.dart';
import '../../../../group/data/model/group/group.dart';
import '../../../../user/data/user_model/user_model.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../model/contact/chat_contact.dart';
import '../../model/massage/massage_model.dart';

class ChatMessageRemoteDataSource {
  final FirebaseFirestore fire;
  final FirebaseStorageRepository storage;

  ChatMessageRemoteDataSource({
    required this.fire,
    required this.storage,
  });

  Future<UserModel?> _getReceiverData(
      String reciveUserId, UserModel sender, bool isGroupChat) async {
    if (isGroupChat) return null;

    if (reciveUserId == sender.uid) return sender;

    final doc = await fire.collection('users').doc(reciveUserId).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    print(" المستقبل غير موجود: $reciveUserId");
    return null;
  }

  Future<void> _saveDatatoContact({
    required String currentUserId,
    required UserModel senderUserData,
    required UserModel? reciverUserData,
    required String text,
    required DateTime time,
    required String chatId,
    required bool isGroupChat,
  }) async {
    try {
      if (isGroupChat) {
        final groupDoc = fire.collection('groups').doc(chatId);
        final groupSnapshot = await groupDoc.get();
        if (!groupSnapshot.exists || groupSnapshot.data() == null) return;

        final groupData = GroupModel.fromMap(groupSnapshot.data()!);
        final updatedUnreadCounts = Map<String, int>.from(groupData.unreadMessageCount);

        for (var uid in groupData.membersUid) {
          if (uid != currentUserId) {
            updatedUnreadCounts[uid] = (updatedUnreadCounts[uid] ?? 0) + 1;
          }
        }

        await groupDoc.update({
          'lastMessage': text,
          'timeSent': time.millisecondsSinceEpoch,
          'unreadMessageCount': updatedUnreadCounts,
        });
      } else if (reciverUserData != null) {
        final receiverChatDoc = await fire
            .collection('users')
            .doc(reciverUserData.uid)
            .collection('chats')
            .doc(currentUserId)
            .get();

        final unreadMessageCount =
        receiverChatDoc.exists ? (receiverChatDoc.data()?['unreadMessageCount'] ?? 0) + 1 : 1;

        final receiver = ChatContactModel(
          name: senderUserData.name,
          prof: senderUserData.profile,
          contactId: senderUserData.uid,
          time: time,
          unreadMessageCount: unreadMessageCount,
          isSeen: false,
          lastMessage: text,
          receiverId: reciverUserData.uid,
          isArchived: false,
          isOnline: senderUserData.isOnline, isLooked:false,
        );

        final sender = ChatContactModel(
          name: reciverUserData.name,
          prof: reciverUserData.profile,
          contactId: reciverUserData.uid,
          time: time,
          isOnline: reciverUserData.isOnline,
          unreadMessageCount: 0,
          isSeen: false,
          lastMessage: text,
          receiverId: reciverUserData.uid,
          isArchived: false, isLooked: false,
        );

        await fire.collection('users').doc(reciverUserData.uid)
            .collection('chats')
            .doc(currentUserId)
            .set(receiver.toMap());

        await fire.collection('users').doc(currentUserId)
            .collection('chats')
            .doc(reciverUserData.uid)
            .set(sender.toMap());
      }
    } catch (e) {
      print("❌ Error in _saveDatatoContact: $e");
    }
  }

  Future<void> _saveMessage({
    required String currentUserId,
    required String chatId,
    required String text,
    required DateTime time,
    required String messageId,
    required String username,
    required EnumData type,
    required String prof,
    required String? proff,
    required MessageReply? messageReply,
    required String senderName,
    required String? receiverName,
    required bool isGroupChat,
  }) async {
    final message = MessageModel(
      senderId: currentUserId,
      chatId: chatId,
      text: text,
      time: time,
      type: type,
      messageId: messageId,
      isSeen: false,
      prof: prof,
      proff: proff ?? '',
      repliedMessage: messageReply?.message ?? '',
      repliedTo: messageReply == null
          ? ''
          : messageReply.isMe
          ? senderName
          : receiverName ?? '',
      repliedMessageType: messageReply?.messageDate ?? EnumData.text,
      usernameRepledTo: messageReply == null
          ? ''
          : messageReply.isMe
          ? senderName
          : receiverName ?? '',
    );

    if (isGroupChat) {
      await fire.collection('groups').doc(chatId).collection('chats').doc(messageId).set(message.toMap());
    } else {
      await fire.collection('users').doc(currentUserId)
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());

      await fire.collection('users').doc(chatId)
          .collection('chats')
          .doc(currentUserId)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());
    }
  }

  Future<String> sendTextMessage({
    required String currentUserId,
    required String text,
    required String reciveUserId,
    required UserModel sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final messageId = const Uuid().v1();
    final time = DateTime.now();
    try {
      final reciverUserData = await _getReceiverData(reciveUserId, sendUser, isGroupChat);

      await _saveDatatoContact(
        currentUserId: currentUserId,
        senderUserData: sendUser,
        reciverUserData: reciverUserData,
        text: text,
        time: time,
        chatId: reciveUserId,
        isGroupChat: isGroupChat,
      );

      await _saveMessage(
        currentUserId: currentUserId,
        chatId: reciveUserId,
        text: text,
        time: time,
        messageId: messageId,
        username: sendUser.name,
        type: EnumData.text,
        prof: sendUser.profile,
        proff: reciverUserData?.profile,
        messageReply: messageReply,
        senderName: sendUser.name,
        receiverName: reciverUserData?.name,
        isGroupChat: isGroupChat,
      );

      return messageId;
    } catch (e, st) {
      print("❌ Error in sendTextMessage: $e");
      print(st);
      rethrow;
    }
  }

  Future<String> sendFileMessage({
    required String currentUserId,
    required File file,
    required String reciveUserId,
    required UserModel senderUserData,
    required EnumData massageEnum,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final messageId = const Uuid().v1();
    final time = DateTime.now();
    try {
      final fileUrl = await storage.storeFiletofirstorage(
        'chat/${massageEnum.type}/${senderUserData.uid}/$reciveUserId/$messageId',
        file,
      );

      final reciverUserData = await _getReceiverData(reciveUserId, senderUserData, isGroupChat);

      final contactMsg = massageEnum == EnumData.text
          ? file.path.split('/').last
          : getContactMessageText(massageEnum);

      await _saveDatatoContact(
        currentUserId: currentUserId,
        senderUserData: senderUserData,
        reciverUserData: reciverUserData,
        text: contactMsg,
        time: time,
        chatId: reciveUserId,
        isGroupChat: isGroupChat,
      );

      await _saveMessage(
        currentUserId: currentUserId,
        chatId: reciveUserId,
        text: fileUrl,
        time: time,
        messageId: messageId,
        username: senderUserData.name,
        type: massageEnum,
        prof: senderUserData.profile,
        proff: reciverUserData?.profile,
        messageReply: messageReply,
        senderName: senderUserData.name,
        receiverName: reciverUserData?.name,
        isGroupChat: isGroupChat,
      );

      return messageId;
    } catch (e, st) {
      print("❌ Error in sendFileMessage: $e");
      print(st);
      rethrow;
    }
  }

  Future<String> sendGIFMessage({
    required String currentUserId,
    required String gif,
    required String reciveUserId,
    required UserModel sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final messageId = const Uuid().v1();
    final time = DateTime.now();
    try {
      final reciverUserData = await _getReceiverData(reciveUserId, sendUser, isGroupChat);

      await _saveDatatoContact(
        currentUserId: currentUserId,
        senderUserData: sendUser,
        reciverUserData: reciverUserData,
        text: 'GIF',
        time: time,
        chatId: reciveUserId,
        isGroupChat: isGroupChat,
      );

      await _saveMessage(
        currentUserId: currentUserId,
        chatId: reciveUserId,
        text: gif,
        time: time,
        messageId: messageId,
        username: sendUser.name,
        type: EnumData.gif,
        prof: sendUser.profile,
        proff: reciverUserData?.profile,
        messageReply: messageReply,
        senderName: sendUser.name,
        receiverName: reciverUserData?.name,
        isGroupChat: isGroupChat,
      );

      return messageId;
    } catch (e, st) {
      print("❌ Error in sendGIFMessage: $e");
      print(st);
      rethrow;
    }
  }

  Future<String> sendLinkMessage({
    required String currentUserId,
    required String link,
    required String reciveUserId,
    required UserModel sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final messageId = const Uuid().v1();
    final time = DateTime.now();
    try {
      final reciverUserData = await _getReceiverData(reciveUserId, sendUser, isGroupChat);

      await _saveDatatoContact(
        currentUserId: currentUserId,
        senderUserData: sendUser,
        reciverUserData: reciverUserData,
        text: ' Link',
        time: time,
        chatId: reciveUserId,
        isGroupChat: isGroupChat,
      );

      await _saveMessage(
        currentUserId: currentUserId,
        chatId: reciveUserId,
        text: link,
        time: time,
        messageId: messageId,
        username: sendUser.name,
        type: EnumData.link,
        prof: sendUser.profile,
        proff: reciverUserData?.profile,
        messageReply: messageReply,
        senderName: sendUser.name,
        receiverName: reciverUserData?.name,
        isGroupChat: isGroupChat,
      );

      return messageId;
    } catch (e, st) {
      print("❌ Error in sendLinkMessage: $e");
      print(st);
      rethrow;
    }
  }

  Stream<List<MessageModel>> getStreamMessages({
    required String currentUserId,
    required String reciveUserId,
  }) {
    return fire.collection('users')
        .doc(currentUserId)
        .collection('chats')
        .doc(reciveUserId)
        .collection('messages')
        .orderBy('time')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  Stream<List<MessageModel>> getGroupChatStream(String groupId) {
    return fire.collection('groups')
        .doc(groupId)
        .collection('chats')
        .orderBy('time')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  Future<void> updateUserStatus({
    required String currentUserId,
    required bool isOnline,
  }) async {
    final userDoc = fire.collection('users').doc(currentUserId);

    await userDoc.set({
      'isOnline': isOnline ? 'online' : 'offline',
      'lastSeen': isOnline ? null : DateTime.now().toUtc().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> setChatMessageSeen({
    required String currentUserId,
    required String reciveUserId,
    required String messageId,
  }) async {
    try {
      await fire.collection('users').doc(currentUserId)
          .collection('chats')
          .doc(reciveUserId)
          .collection('messages')
          .doc(messageId)
          .update({'isSeen': true});

      await fire.collection('users').doc(reciveUserId)
          .collection('chats')
          .doc(currentUserId)
          .collection('messages')
          .doc(messageId)
          .update({'isSeen': true});
    } catch (e) {
      print(' Error in setChatMessageSeen: $e');
    }
  }

  Future<void> deleteMessage({
    required String currentUserId,
    required String reciveUserId,
    required String messageId,
  }) async {
    try {
      await fire.collection('users')
          .doc(currentUserId)
          .collection('chats')
          .doc(reciveUserId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e, stackTrace) {
      print(' Error deleting message: $e');
      print(stackTrace);
    }
  }
}

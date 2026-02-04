import 'dart:io';

import '../../../../user/domain/entities/user_entity.dart';
import '../../../../user/data/user_model/user_model.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../../domain/repository/massage/chat_message_repository.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../datasorce/massage/chat_massage_remote_datasource.dart';
import '../../model/massage/massage_model.dart';

class ChatMessageRepositoryImpl implements IChatMessageRepository {
  final ChatMessageRemoteDataSource remoteDataSource;

  ChatMessageRepositoryImpl({required this.remoteDataSource});

  @override
  Future<String> sendTextMessage({
    required String currentUserId,
    required String text,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) {
    final userModel = UserModel.fromEntity(sendUser);

    return remoteDataSource.sendTextMessage(
      currentUserId: currentUserId,
      text: text,
      reciveUserId: chatId,
      sendUser: userModel,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }

  @override
  Future<String> sendLinkMessage({
    required String currentUserId,
    required String link,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) {
    final userModel = UserModel.fromEntity(sendUser);

    return remoteDataSource.sendLinkMessage(
      currentUserId: currentUserId,
      link: link,
      reciveUserId: chatId,
      sendUser: userModel,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }

  @override
  Future<String> sendFileMessage({
    required String currentUserId,
    required File file,
    required String chatId,
    required UserEntity senderUserDate,
    required EnumData massageEnum,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) {
    final userModel = UserModel.fromEntity(senderUserDate);

    return remoteDataSource.sendFileMessage(
      currentUserId: currentUserId,
      file: file,
      reciveUserId: chatId,
      senderUserData: userModel,
      massageEnum: massageEnum,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }

  @override
  Future<String> sendGIFMessage({
    required String currentUserId,
    required String gif,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) {
    final userModel = UserModel.fromEntity(sendUser);

    return remoteDataSource.sendGIFMessage(
      currentUserId: currentUserId,
      gif: gif,
      reciveUserId: chatId,
      sendUser: userModel,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }

  @override
  Stream<List<MessageModel>> getStreamMessages({
    required String currentUserId,
    required String chatId,
  }) {
    return remoteDataSource.getStreamMessages(
      currentUserId: currentUserId,
      reciveUserId: chatId,
    );
  }
  @override
  Stream<List<MessageModel>> getGroupChatStream(String groupId) {
    return remoteDataSource.getGroupChatStream(groupId);
  }

  @override
  Future<void> deleteMessage({
    required String currentUserId,
    required String chatId,
    required String messageId,
  }) {
    return remoteDataSource.deleteMessage(
      currentUserId: currentUserId,
      reciveUserId: chatId,
      messageId: messageId,
    );
  }

  @override
  Future<void> setChatMessageSeen({
    required String currentUserId,
    required String chatId,
    required String messageId,
  }) {
    return remoteDataSource.setChatMessageSeen(
      currentUserId: currentUserId,
      reciveUserId: chatId,
      messageId: messageId,
    );
  }



}

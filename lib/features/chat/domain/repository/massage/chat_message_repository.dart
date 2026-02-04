import 'dart:io';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../entities/message/message_entity.dart';


abstract class IChatMessageRepository {
  Future<String> sendTextMessage({
    required String currentUserId,
    required String text,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  });

  Future<String> sendFileMessage({
    required String currentUserId,
    required File file,
    required String chatId,
    required UserEntity senderUserDate,
    required EnumData massageEnum,
    required MessageReply? messageReply,
    required bool isGroupChat,
  });

  Future<String> sendGIFMessage({
    required String currentUserId,
    required String gif,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  });

  Future<String> sendLinkMessage({
    required String currentUserId,
    required String link,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  });

  Stream<List<MessageEntity>> getStreamMessages({
    required String currentUserId,
    required String chatId,
  });

  Stream<List<MessageEntity>> getGroupChatStream(String groupId);

  Future<void> deleteMessage({
    required String currentUserId,
    required String chatId,
    required String messageId,
  });

  Future<void> setChatMessageSeen({
    required String currentUserId,
    required String chatId,
    required String messageId,
  });


}

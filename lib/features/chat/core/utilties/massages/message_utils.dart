
import '../../../domain/entities/message/message_entity.dart';
import '../../../presentaion/state/massage/model/local/local_blocked_message.dart';
import '../../../presentaion/state/massage/model/temp/temp_message_wrapper_entity.dart';
import '../helpers/message_type_enum.dart';

class MessageUtils {

  static DateTime extractTime(dynamic msg) {

    if (msg is MessageEntity) return msg.time;
    if (msg is TempMessageWrapper) return msg.time;
    if (msg is LocalBlockedMessage) return msg.time;
    return DateTime.now();
  }
  static bool isMe(dynamic msg, String currentUserId) {
    final senderId = extractSenderId(msg);
    return senderId == currentUserId;
  }
  static String extractSenderId(dynamic msg) {

    if (msg is MessageEntity) return msg.senderId;
    if (msg is TempMessageWrapper) return msg.senderId;
    if (msg is LocalBlockedMessage) return msg.senderId ?? '';
    return '';
  }

  static String extractText(dynamic msg) {

    if (msg is MessageEntity) return msg.text;
    if (msg is TempMessageWrapper) return msg.text;
    if (msg is LocalBlockedMessage) return msg.text ?? '';
    return '';
  }

  static EnumData extractType(dynamic msg) {

    if (msg is MessageEntity) return msg.type;
    if (msg is TempMessageWrapper) return msg.type;
    if (msg is LocalBlockedMessage) return msg.type ?? EnumData.text;
    return EnumData.text;
  }

  static String extractMessageId(dynamic msg) {

    if (msg is MessageEntity) return msg.messageId;
    if (msg is TempMessageWrapper) return msg.messageId;
    if (msg is LocalBlockedMessage) return msg.chatId ?? '';
    return '';
  }

  static String extractChatId(dynamic msg) {

    if (msg is MessageEntity) return msg.chatId;
    if (msg is TempMessageWrapper) return msg.chatId;
    if (msg is LocalBlockedMessage) return msg.chatId ?? '';
    return '';
  }
  static String extractGroupIdId(dynamic msg) {

    if (msg is MessageEntity) return msg.chatId;
    if (msg is TempMessageWrapper) return msg.chatId;
    return '';
  }
  static String extractRepliedMessage(dynamic msg) {

    if (msg is MessageEntity) return msg.repliedMessage;
    if (msg is TempMessageWrapper) return msg.repliedMessage;
    return '';
  }

  static String extractRepliedTo(dynamic msg) {
    if (msg is MessageEntity) return msg.repliedTo ?? '';
    if (msg is TempMessageWrapper) return msg.repliedTo ?? '';
    return '';
  }

  static EnumData extractRepliedMessageType(dynamic msg) {

    if (msg is MessageEntity) return msg.repliedMessageType;
    if (msg is TempMessageWrapper) return msg.repliedMessageType;
    return EnumData.text;
  }

  static bool extractIsSeen(dynamic msg) {

    if (msg is MessageEntity) return msg.isSeen;
    if (msg is TempMessageWrapper) return msg.isSeen;
    return false;
  }

  static String extractProfileUrl(dynamic msg) {

    if (msg is MessageEntity) return msg.prof;
    if (msg is TempMessageWrapper) return msg.prof;
    if (msg is LocalBlockedMessage) return msg.prof ?? '';
    return '';
  }
}

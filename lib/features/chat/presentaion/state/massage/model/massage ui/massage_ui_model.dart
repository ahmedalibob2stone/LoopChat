

  import '../../../../../core/utilties/helpers/message_type_enum.dart';
import '../temp/temp_message_wrapper_entity.dart';


  class MessageUIModel {
    final String message;
    final String date;
    final EnumData type;
    final String? repliedText;
    final String uid;
    final String chatId;
    final String messageId;
    final bool isSeen;
    final String? profileUrl;
    final EnumData? repliedMessageType;

    final bool isLocalBlocked;
    final bool isTempMessage;
    final TempMessageWrapper? tempMessage;
    final String? username;

    MessageUIModel({
      required this.message,
      required this.date,
      required this.type,
      this.repliedText,
      required this.uid,
      required this.chatId,
      required this.messageId,
      required this.isSeen,
      required this.profileUrl,
      required   this.isLocalBlocked,
      required this.isTempMessage,
      this.tempMessage,
      required this.username,
      required this.repliedMessageType,
    });
  }


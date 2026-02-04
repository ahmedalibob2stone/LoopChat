

  import 'dart:io';

  import '../../core/utilties/helpers/message_type_enum.dart';
import '../../presentaion/state/massage/model/local/local_blocked_message.dart';
  import '../../presentaion/state/massage/model/temp/temp_massage_entity.dart';

  class MessageFactory {
    static String makeTempId() => 'temp_${DateTime.now().millisecondsSinceEpoch}';
    static String makeServerId() => 'msg_${DateTime.now().millisecondsSinceEpoch}';

    static TempMessage createTempMessage({
      required String text,
      required String chatId,
      EnumData type = EnumData.text,
      String? repliedText,
      EnumData? repliedMessageType,
      String? serverMessageId,
    }) {
      return TempMessage(
        id: makeTempId(),
        text: text,
        type: type,
        time: DateTime.now(),
        chatId: chatId,
        repliedText: repliedText,
        repliedMessageType: repliedMessageType,
        serverMessageId: serverMessageId ?? makeServerId(), link: '', gifUrl: '',
      );
    }

    static LocalBlockedMessage createLocalBlockedMessage({
      required String text,
      required String chatId,
      required EnumData type,
      required String senderId,
      String? username,
      File? file,
      String? gifUrl,
      String? repliedText,
      EnumData? repliedMessageType,
    }) {
      return LocalBlockedMessage(
        messageId: 'local_${DateTime.now().millisecondsSinceEpoch}',
        chatId: chatId,
        text: text,
        type: type,
        senderId: senderId,
        time: DateTime.now(),
        filePath: file?.path,
        gifUrl: gifUrl,
        repliedMessage: repliedText ?? '',
        repliedMessageType: repliedMessageType ?? EnumData.text,
        isLocalBlocked: true,
        usernameRepledTo: username ?? '',
      );
    }
  }

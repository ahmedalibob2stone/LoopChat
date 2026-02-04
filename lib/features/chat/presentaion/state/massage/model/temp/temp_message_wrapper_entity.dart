import 'package:loopchat/features/chat/presentaion/state/massage/model/temp/temp_massage_entity.dart';

import '../../../../../core/utilties/helpers/message_type_enum.dart';
  import '../../../../../domain/entities/message/message_entity.dart';

  class TempMessageWrapper implements BaseMessage{
    final TempMessage temp;

    @override
    final String senderId;

    @override
    final String chatId;

    TempMessageWrapper({
      required this.temp,
      required this.chatId,
      required this.senderId,

    });
    factory TempMessageWrapper.fromTempMessage({
      required TempMessage temp,
      required String senderId,
    }) {
      return TempMessageWrapper(
        temp: temp,
        chatId: temp.chatId,
        senderId: senderId,
      );
    }
    @override
    String get text {
      if (temp.type == EnumData.text) {
        return temp.text ?? "";
      } else if (temp.file != null) {
        return temp.file!.path.split('/').last;
      }
      return "";
    }


    @override
    DateTime get time => temp.time;



    @override
    EnumData get type => temp.type;

    @override
    bool get isSeen => false;

    @override
    String get repliedMessage => "";

    @override
    EnumData get repliedMessageType => EnumData.text;

    @override
    String get repliedTo => "";

    @override
    String get prof => "";

    @override
    String get proff => "";
    @override
    String get usernameRepledTo=> "";
    @override
    String get messageId => temp.serverMessageId ?? temp.id;

  }

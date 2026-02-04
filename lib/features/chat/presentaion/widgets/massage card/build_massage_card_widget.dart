import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../state/massage/model/temp/temp_message_wrapper_entity.dart';
import 'build_massage_content_widget.dart';
import 'build_replay_massage_widget.dart';
import 'build_times_tamp_and_seen.dart';

class BuildMassageCardWidget extends StatelessWidget {
  final String message;
  final String date;
  final EnumData type;
  final String repliedText;
  final String username;
  final EnumData repliedMessageType;
  final bool isSeen;
  final String chatId;
  final String messageId;
  final String profileUrl;
  final bool isLocalBlocked;
  final bool isTempMessage;
  final bool isGroupChat;
  final VoidCallback? onLongPressMessage;
  final VoidCallback? handleReply;
  final bool isReplying;
  final TempMessageWrapper? tempMessage;

  final double replyMaxWidth;
  const BuildMassageCardWidget({
    Key? key,
    required this.message,
    required this.date,
    required this.type,
    required this.repliedText,
    required this.username,
    required this.repliedMessageType,
    required this.chatId,
    required this.messageId,
    required this.isSeen,
    required this.profileUrl,
    required this.isLocalBlocked ,
    required this.isTempMessage,
    required this.isGroupChat,
    required this.onLongPressMessage,
    required this.tempMessage,

    required this.handleReply,
    required this.isReplying,
    required this.replyMaxWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: onLongPressMessage != null ? () => onLongPressMessage!() : null,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: AppColors.messageCard,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Stack(
          children: [
            Padding(
              padding:

              type == EnumData.text
                  ? const EdgeInsets.fromLTRB(10, 5, 10, 20) :
              type == EnumData.replaymassage
                  ? const EdgeInsets.fromLTRB(20, 5, 25, 25)
                  : const EdgeInsets.fromLTRB(5, 5, 5, 25),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [


                  if (isReplying) BuildReplayMassageWidget(
                    repliedText: repliedText,
                    username: username,
                    repliedMessageType: repliedMessageType,
                    chatId: chatId,
                    replyMaxWidth: replyMaxWidth,),
                  BuildMassageContentWidget(
                    message: message,
                    type: type,
                    chatId: chatId,
                    isTempMessage: isTempMessage,
                    tempMessage:tempMessage,
                  ),

                ],
              ),
            ),
            BuildTimesTampAndSeen(date: date, isSeen: isSeen, isLocalBlocked: isLocalBlocked,
              isTempMessage: isTempMessage,),
          ],
        ),
      ),
    );
  }
}

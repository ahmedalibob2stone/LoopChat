
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swipe_to/swipe_to.dart';


import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../state/massage/model/temp/temp_message_wrapper_entity.dart';
import 'build_massage_card_widget.dart';

class MyMessageCard extends ConsumerWidget {
  final String message;
  final String date;
  final EnumData type;
  final VoidCallback onLeftSwipe;
  final String repliedText;
  final String username;
  final EnumData repliedMessageType;
  final String uid;
  final bool isSeen;
  final String chatId;
  final String messageId;
  final String profileUrl;
  final bool isLocalBlocked;
  final bool isTempMessage;
  final TempMessageWrapper? tempMessage;
  final bool isGroupChat;
  final VoidCallback? onLongPressMessage;
  final VoidCallback? handleReply;
  final double replyMaxWidth;

  const MyMessageCard({
    Key? key,
    required this.message,
    required this.date,
    required this.type,
    required this.onLeftSwipe,
    required this.repliedText,
    required this.username,
    required this.repliedMessageType,
    required this.uid,
    required this.chatId,
    required this.messageId,
    required this.isSeen,
    required this.profileUrl,
    this.isLocalBlocked = false,
    this.isTempMessage = false,
    this.tempMessage,
    required this.isGroupChat,
    required this.onLongPressMessage,
    required this.handleReply,
    required this.replyMaxWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReplying = repliedText.isNotEmpty;
    final width = MediaQuery.of(context).size.width;

    return SwipeTo(
      onLeftSwipe: (_) => onLeftSwipe(),
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * 0.8),
          child: Stack(
            children: [
              BuildMassageCardWidget(
                 message: message,
                date:date, type: type,
                repliedText: repliedText, username: username,
                repliedMessageType: repliedMessageType,
                chatId: chatId, messageId: messageId,
                isSeen: isSeen, profileUrl: profileUrl,
                isGroupChat: isGroupChat, onLongPressMessage: onLongPressMessage,
                tempMessage: tempMessage, handleReply: handleReply,
                isReplying: isReplying, replyMaxWidth: replyMaxWidth, isLocalBlocked: isLocalBlocked,
                isTempMessage: isTempMessage,),

            ],
          ),
        ),
      ),
    );
  }


}

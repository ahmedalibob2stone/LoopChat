import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../../../core/widgets/loading/loading_widget.dart';
import '../../../../../core/utilties/massages/message_utils.dart';
import '../../../../../domain/entities/message/message_entity.dart';
import '../../../../provider/massage/stream/massage_replay_provider.dart';
import '../../../../provider/massage/viewmodel/delet/delet_massage_viewmodel_provider.dart';
import '../../../../provider/massage/viewmodel/information/chat_list_group_viewmodel_provider.dart';
import '../../../../provider/massage/viewmodel/information/chat_list_user_viewmodel_provider.dart';
import '../../../../state/massage/massage replay/massage_replay.dart';
import '../../../../state/massage/model/local/local_blocked_message.dart';
import '../../../../state/massage/model/temp/temp_message_wrapper_entity.dart';
import '../../../../widgets/massage card/my_massage_card_widget.dart';
import '../../../../widgets/sender massage card/senderMassage.dart';

class ChatList extends ConsumerStatefulWidget {
  const ChatList({
    Key? key,
    required this.isGroupChat,
    required this.chatId,
  }) : super(key: key);

  final String chatId;
  final bool isGroupChat;

  @override
  ConsumerState<ChatList> createState() => _ChatListState();
}

class _ChatListState extends ConsumerState<ChatList> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {



    List<BaseMessage> messages = [];

    bool isLoading = false;
    String? error;
  final  isMe=ref.read(chatListViewModelProvider(widget.chatId).notifier);

    if (widget.isGroupChat) {
      final state = ref.watch(groupChatListViewModelProvider(widget.chatId));

      if (state.isLoading) return const Loading();
      if (state.error != null) return Center(child: Text('An error occurred${state.error}'));

      messages = state.messages;

    } else {
      final state = ref.watch(chatListViewModelProvider(widget.chatId));

      isLoading = state.isLoading;
      error = state.error;
      messages = state.messages;
    }

    if (isLoading) return const Loading();
    if (error != null) return Center(child: Text('An error occurred: $error'));


    return ListView.builder(
      controller: _scrollController,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final currentMessage = messages[index];
        final previousMessage = index > 0 ? messages[index - 1] : null;
        bool showDateHeader = previousMessage == null ||
            MessageUtils.extractTime(currentMessage).day != MessageUtils.extractTime(previousMessage).day;

        return MessageItemWrapper(
          reciverUserId: widget.chatId,
          message: currentMessage,
          isGroupChat: widget.isGroupChat,
          showDateHeader: showDateHeader,
          isMe:isMe.isMyMessage(currentMessage),
          username:currentMessage.repliedTo,

        );
      },
    );
  }
}

class MessageItemWrapper extends StatelessWidget {
  final String reciverUserId;
  final dynamic message;
  final bool isGroupChat;
  final bool showDateHeader;
   final bool isMe;
  final String username;

  const MessageItemWrapper({
    required this.reciverUserId,
    required this.message,
    required this.isGroupChat,
    required this.showDateHeader,
    required this.isMe,
    required this.username,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    double replyMaxWidth = width * 0.5;

    return Consumer(

      builder: (context, ref, _) {

    final bool isLocalBlocked = message is LocalBlockedMessage;
        final bool isTempMessage = message is TempMessageWrapper;
        final TempMessageWrapper? tempMessage =
        isTempMessage ? message as TempMessageWrapper : null;
    final bool Me = isMe;

    void handleDeleteMessage() {

            showDialog(
              context: context,
              builder: (_) {
                return SimpleDialog(
                  children: [
                    SimpleDialogOption(
                      child: const Text("Delete Message"),
                      onPressed: () {
                        ref
                            .read(deleteMassagesViewModelProvider.notifier)
                            .deleteMessage(message: message, isGroupChat: isGroupChat

                        );
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              },
            );

        }
        void handleReplyMessage() { ref.read(
            messageReplyProvider.notifier).state =
            MessageReply( message: MessageUtils.extractText(message), isMe: Me,
              messageDate: MessageUtils.extractType(message), );
        }

        return Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showDateHeader)

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Center(
                    child: Text(
                      DateFormat('dd MMM yyyy').format(MessageUtils.extractTime(message)),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
          if (Me)
          MyMessageCard(
          key: isTempMessage &&tempMessage != null
          ? ValueKey(tempMessage!.temp.id)
              : ValueKey(message.messageId),
            message: MessageUtils.extractText(message),
            date: DateFormat.Hm().format(MessageUtils.extractTime(message)),
            type: MessageUtils.extractType(message),
            repliedText: MessageUtils.extractRepliedMessage(message),
          onLeftSwipe: handleReplyMessage,
            username: username,
            uid: MessageUtils.extractSenderId(message),
            chatId: MessageUtils.extractChatId(message),
            messageId: MessageUtils.extractMessageId(message),
            isSeen: MessageUtils.extractIsSeen(message),
            profileUrl: MessageUtils.extractProfileUrl(message),
            repliedMessageType: MessageUtils.extractRepliedMessageType(message),
            isLocalBlocked: isLocalBlocked,
            isTempMessage: isTempMessage,
            tempMessage: tempMessage,
          isGroupChat: isGroupChat,
          onLongPressMessage: handleDeleteMessage,
          handleReply: handleReplyMessage,
          replyMaxWidth: replyMaxWidth,
          )
          else
          SenderMessageCard(
            message: MessageUtils.extractText(message),
            date: DateFormat.Hm().format(MessageUtils.extractTime(message)),
            type: MessageUtils.extractType(message),
          onRightSwipe: handleReplyMessage,
            username: username,
            repliedMessageType: MessageUtils.extractRepliedMessageType(message),
            repliedText: MessageUtils.extractRepliedMessage(message),
            profileUrl: MessageUtils.extractProfileUrl(message),
          isGroupChat: isGroupChat,
            chatId: MessageUtils.extractChatId(message),
          )

          ],
          ),
        );
      },
    );
  }
}


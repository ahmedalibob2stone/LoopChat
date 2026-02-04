import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/domain/usecase/blocking/is_blocked_users_usecase.dart';

import '../../../../core/utilties/extract_firest_url.dart';
import '../../../../core/utilties/helpers/message_type_enum.dart';
import '../../../../domain/helpers/massage_factory.dart';

import '../../../../domain/usecase/massage/send_link_message_usecase.dart';
import '../../../../domain/usecase/massage/send_text_message_usecase.dart';

import '../../../state/massage/massage replay/massage_replay.dart';
import '../../../state/massage/model/notifier/local_blocked_message_notifier.dart';
import '../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
import '../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../state/massage/sending/chat_input_state.dart';

class TextLinkMessageViewModel extends StateNotifier<ChatInputState> {
  final TempMessageNotifier tempMessageNotifier;
  final LocalBlockedMessagesNotifier localBlockedNotifier;
  final SendTextMessageUseCase sendTextMessageUseCase;
  final SendLinkMessageUseCase sendLinkMessageUseCase;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final StateController<bool> scrollToBottomController;
  final StateController<MessageReply?> messageReplyController;
  final  currentUser;
  final currentUserUid;
  TextLinkMessageViewModel({
    required this.tempMessageNotifier,
    required this.localBlockedNotifier,
    required this.sendTextMessageUseCase,

    required this.sendLinkMessageUseCase,
    required this.isBlockedUsersUseCase,
    required this.scrollToBottomController,
    required this.messageReplyController,
    required this.currentUser,
    required this.currentUserUid,

  }) : super(const ChatInputState());
  ExtractFirestUrl _extractFirestUrl=ExtractFirestUrl();

  void updateMessageText(String text) {
    state = state.copyWith(isShowSendMessage: text.isNotEmpty);
  }

  Future<String> sendText({
    required String text,
    required String chatId,
    required bool isGroupChat,
    required String username
  }) async {


    final trimmed = text.trim();
    if (trimmed.isEmpty) throw Exception('empty_text');


    state = state.copyWith(isProcessing: true, error: null);

    final messageReply = messageReplyController.state;
    final tempId = MessageFactory.makeTempId();
    final serverMessageId = MessageFactory.makeServerId();
    final tempType = messageReply != null ? EnumData.replaymassage : EnumData.text;

    tempMessageNotifier.addTempMessage(
      TempMessage(
        id: tempId,
        type: tempType,
        time: DateTime.now(),
        serverMessageId: serverMessageId,
        isUploaded: false,
        isSentToServer: false,
        progress: 1.0,
        text: trimmed,
        link: "",
        gifUrl: '',
        chatId: chatId,
        repliedText: messageReply?.message,
        repliedMessageType: messageReply?.messageDate,
      ),
    );

    final isBlocked = await isBlockedUsersUseCase.isBlocked(
      otherUserId: chatId,
    );
    final iBlocked = isBlocked['iBlocked'] ?? false;
    final heBlocked = isBlocked['heBlocked'] ?? false;
    if (iBlocked || heBlocked) {
      tempMessageNotifier.removeTempMessage(tempId);

      final local=MessageFactory.createLocalBlockedMessage(

        text: trimmed,
        type: EnumData.text,
        senderId:  currentUser.uid,
        repliedText: messageReply?.message,
        repliedMessageType: messageReply?.messageDate,
        chatId: chatId, username:username ,
      );
      localBlockedNotifier.addLocalBlockedMessage(local);
      scrollToBottomController.state = true;
      messageReplyController.state = null;
      state = state.copyWith(isProcessing: false,blockMassage:'user is blocked');
      return 'blocked';
    }

    try {
      final serverMessageId = await sendTextMessageUseCase.execute(
        text: text,
        chatId: chatId,
        sendUser: currentUser,
        messageReply: messageReply,
        isGroupChat: isGroupChat,
      );

      tempMessageNotifier.markAsSent(tempId, serverMessageId);

      scrollToBottomController.state = true;
      messageReplyController.state = null;
      state = state.copyWith(isProcessing: false, isShowSendMessage: false);
      return serverMessageId;

    } catch (e) {
      tempMessageNotifier.removeTempMessage(tempId);
      state = state.copyWith(isProcessing: false, error: e.toString());
      rethrow;

    }
  }



  Future<String> sendLink({
    required String url,
    required String chatId,
    required bool isGroupChat,
    required String username,

  }) async {

    state = state.copyWith(isProcessing: true);
    final messageReply = messageReplyController.state;

    final tempId = MessageFactory.makeTempId();
    final serverId = MessageFactory.makeServerId();
    final tempType = messageReply != null ? EnumData.replaymassage : EnumData.link;
    tempMessageNotifier.addTempMessage(
      TempMessage(
        id: tempId,
        type: tempType,
        time: DateTime.now(),
        serverMessageId: serverId,
        progress: 0.0,
        isUploaded: false,
        isSentToServer: false,
        text: '',
        link: url,
        gifUrl: '',
        chatId: chatId,
        repliedText: messageReply?.message,
        repliedMessageType: messageReply?.messageDate,
      ),
    );

    final isBlocked = await isBlockedUsersUseCase.isBlocked(
      otherUserId: chatId,
    );
    final iBlocked = isBlocked['iBlocked'] ?? false;
    final heBlocked = isBlocked['heBlocked'] ?? false;
    if (iBlocked || heBlocked) {
      tempMessageNotifier.removeTempMessage(tempId);
    final local=  MessageFactory.createLocalBlockedMessage(
        text: url,
        type: EnumData.link,
        senderId:  currentUser.uid,
        repliedText: messageReply?.message,
        repliedMessageType: messageReply?.messageDate,
        chatId: chatId, username:username,
      );
      localBlockedNotifier.addLocalBlockedMessage(local);
      scrollToBottomController.state = true;
      messageReplyController.state = null;
      state = state.copyWith(isProcessing: false,blockMassage:'user is blocked');
      return 'blocked';
    }
    try {
      final sentServerMessageId = await sendLinkMessageUseCase.call(
        link: url,
        chatId: chatId,
        sendUser: currentUser,
        messageReply: messageReply,
        isGroupChat: isGroupChat,
      );

      tempMessageNotifier.markUploadComplete(tempId);
      tempMessageNotifier.markAsSent(tempId, sentServerMessageId);
      messageReplyController.state = null;
      scrollToBottomController.state = true;
      state = state.copyWith(isProcessing: false);

      return sentServerMessageId;
    } catch (e) {
      tempMessageNotifier.removeTempMessage(tempId);
      state = state.copyWith(isProcessing: false, error: e.toString());
      rethrow;
    }
  }

  Future<String> sendMessage({
    required String text, required String chatId,
    required bool isGroupChat, required String username}) async {
    final url = _extractFirestUrl.extractFirstUrl(text);
    if(text.isEmpty) return '' ;

    if(url != null) {
      return await sendLink(url:url, chatId: chatId, isGroupChat: isGroupChat, username: username);
    } else {
      return await sendText(text: text, chatId: chatId, isGroupChat: isGroupChat, username: username);
    }
  }


}


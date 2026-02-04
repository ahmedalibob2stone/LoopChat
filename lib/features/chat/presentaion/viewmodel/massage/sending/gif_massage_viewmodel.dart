import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/domain/usecase/blocking/is_blocked_users_usecase.dart';

import '../../../../../../core/utilities/picking/pick_gif.dart';
import '../../../../core/utilties/helpers/message_type_enum.dart';
import '../../../../domain/helpers/massage_factory.dart';

import '../../../../domain/usecase/massage/send_gif_message_usecase.dart';


import '../../../state/massage/massage replay/massage_replay.dart';
import '../../../state/massage/model/notifier/local_blocked_message_notifier.dart';
import '../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
import '../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../state/massage/sending/chat_input_state.dart';

class GifMessageViewModel  extends StateNotifier<ChatInputState> {
  final TempMessageNotifier tempMessageNotifier;
  final LocalBlockedMessagesNotifier localBlockedNotifier;

  final SendGifMessageUseCase sendGIFMessageUseCase;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final StateController<bool> scrollToBottomController;
  final StateController<MessageReply?> messageReplyController;
  final currentUser;
  final currentUserUid;


  GifMessageViewModel ({
    required this.tempMessageNotifier,
    required this.localBlockedNotifier,

    required this.sendGIFMessageUseCase,
    required this.isBlockedUsersUseCase,
    required this.scrollToBottomController,
    required this.messageReplyController,
    required this.currentUser,
    required this.currentUserUid,

  }) : super(const ChatInputState());
  final PickGifs pickGifs=PickGifs();





  Future<String> sendGif({
    required String gifUrl,
    required String chatId,
    required bool isGroupChat,
    required String username,

  }) async {

    state = state.copyWith(isProcessing: true);

    final messageReply = messageReplyController.state;
    final tempId = MessageFactory.makeTempId();
    final serverMessageId = MessageFactory.makeServerId();
    final tempType = messageReply != null ? EnumData.replaymassage : EnumData.gif;

    tempMessageNotifier.addTempMessage(
      TempMessage(
        id: tempId,
        type: tempType,
        time: DateTime.now(),
        serverMessageId: serverMessageId,
        progress: 0.0,
        isUploaded: false,
        isSentToServer: false,
        text: '',
        link: '',
        gifUrl: gifUrl,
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
      final local =   MessageFactory.createLocalBlockedMessage(
        text: gifUrl,
        type: EnumData.gif,
        senderId: currentUser.uid,
        gifUrl: gifUrl,
        repliedText: messageReply?.message,
        repliedMessageType: messageReply?.messageDate,
        chatId: chatId, username: username,
      );
      localBlockedNotifier.addLocalBlockedMessage(local);
      scrollToBottomController.state = true;
      messageReplyController.state = null;

      state = state.copyWith(isProcessing: false,blockMassage:'user is blocked');

      return 'blocked';

    }

    try {
      final sentServerMessageId = await sendGIFMessageUseCase.execute(
        gif: gifUrl,
        chatId: chatId,
        sendUser: currentUser,
        messageReply: messageReply,
        isGroupChat: isGroupChat,
      );

      tempMessageNotifier.markUploadComplete(tempId);
      tempMessageNotifier.markAsSent(tempId, sentServerMessageId);
      scrollToBottomController.state = true;
      messageReplyController.state = null;
      state = state.copyWith(isProcessing: false);

      return sentServerMessageId;
    } catch (e) {
      tempMessageNotifier.removeTempMessage(tempId);
      state = state.copyWith(isProcessing: false, error: e.toString());
      rethrow;
    }
  }



}


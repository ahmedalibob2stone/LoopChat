import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_sound/public/flutter_sound_recorder.dart';
import 'package:loopchat/features/profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../../../core/utilities/picking/pick_image.dart';
import '../../../../../../core/utilities/picking/pick_video.dart';
import '../../../../core/utilties/helpers/message_type_enum.dart';
import '../../../../core/utilties/upload_file.dart';
import '../../../../domain/helpers/massage_factory.dart';
import '../../../../domain/usecase/massage/send_file_message_usecase.dart';
import '../../../state/massage/massage replay/massage_replay.dart';
import '../../../state/massage/model/notifier/local_blocked_message_notifier.dart';
import '../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
import '../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../state/massage/sending/chat_input_state.dart';

class FileMessageViewModel  extends StateNotifier<ChatInputState> {
  final TempMessageNotifier tempMessageNotifier;
  final LocalBlockedMessagesNotifier localBlockedNotifier;
  final SendFileMessageUseCase sendFileMessageUseCase;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final StateController<bool> scrollToBottomController;
  final StateController<MessageReply?> messageReplyController;
  final currentUser;
  final currentUserUid;

  final FlutterSoundRecorder soundRecorder = FlutterSoundRecorder();

  FileMessageViewModel ({
    required this.tempMessageNotifier,
    required this.localBlockedNotifier,
    required this.sendFileMessageUseCase,

    required this.isBlockedUsersUseCase,
    required this.scrollToBottomController,
    required this.messageReplyController,
    required this.currentUser,
    required this.currentUserUid,

  }) : super(ChatInputState()) {

  }


  final UploadFileTo _upload=UploadFileTo();
  final FocusNode focusNode = FocusNode();
  final PickImages pickImage=PickImages();
  final PickVideo pickVideo=PickVideo();

  Future<String> sendFile( {
    required File file,
    required EnumData type,
    required String chatId,
    required bool isGroupChat,
    required String username,
  }) async {

    state = state.copyWith(isProcessing: true);
    final messageReply = messageReplyController.state;
    final tempId = MessageFactory.makeServerId();
    final serverMessageId =MessageFactory.makeServerId();
    final tempType = messageReply != null ? EnumData.replaymassage : type;

    tempMessageNotifier.addTempMessage(
      TempMessage(
        id: tempId,
        file: file,
        type: tempType,
        time: DateTime.now(),
        serverMessageId: serverMessageId,
        progress: 0.0,
        isUploaded: false,
        isSentToServer: false,
        text: '',
        link: '',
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

      final local =   MessageFactory.createLocalBlockedMessage(
        text: file.path.split('/').last,
        type: type,
        senderId: currentUser.uid,
        file: file,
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
      final uploadedUrl = await _upload.uploadFile(file, (progress) {
        tempMessageNotifier.updateProgress(tempId, progress);
      });

      tempMessageNotifier.markUploadComplete(tempId);

      final sentServerMessageId = await sendFileMessageUseCase.execute(
        file: File(uploadedUrl),
        chatId: chatId,
        senderUserDate: currentUser,
        massageEnum: type,
        messageReply: messageReply,
        isGroupChat: isGroupChat,
      );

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
  Future<void> SelectImage(String chatId,bool isGroupChat,String username) async {
    try{
      File? image = await pickImage.pickImageFromGallery();
      if (image != null) sendFile(
          file: image, type:  EnumData.image, chatId:chatId, isGroupChat: isGroupChat, username:username);

    }catch(e){
      state = state.copyWith( error:'failed select image try agine ');

    }

  }

  Future<void> SelectVideo(String chatId,bool isGroupChat,String username) async {
    try{
      File? video = await pickVideo.pickVideoFromGallery();
      if (video != null) sendFile(file:video, type:EnumData.video, chatId: chatId,username: username, isGroupChat:isGroupChat);
    } catch(e){
      state = state.copyWith( error:'failed select video try agine ');

    }

    
  }
  Future<void> initRecorder() async {
    final status = await Permission.microphone.request();

    if (status != PermissionStatus.granted) {
      state = state.copyWith(
        error: 'Microphone permission denied!',
        isRecording: false,
      );
      return;
    }

    await soundRecorder.openRecorder();
    await soundRecorder.setSubscriptionDuration(const Duration(milliseconds: 500));

    state = state.copyWith(isRecording: false);
  }



  void toggleEmoji() {
    if (state.isShowEmoji) {
      // لو الإيموجي مفتوح، نرجع التركيز للـ TextField
      focusNode.requestFocus();
      state = state.copyWith(isShowEmoji: false);
    }{
      // لو الإيموجي مغلق، نفصل لوحة المفاتيح
      focusNode.unfocus();
      // نضيف تأخير صغير حتى يختفي الـ keyboard قبل ظهور الإيموجي
      Future.delayed(const Duration(milliseconds: 100), () {
        state = state.copyWith(isShowEmoji: true);
      });
    }
  }


  void updateMessageText(String text) {
    state = state.copyWith(isShowSendMessage: text.isNotEmpty);
  }
  Future<void> handleRecording(
      String chatId,
      bool isGroup,
      String username,
      ) async {

    final tempDir = await getTemporaryDirectory();
    final path = '${tempDir.path}/flutter_sound.aac';

    if (!state.isRecording) {
      await soundRecorder.startRecorder(toFile: path);
      state = state.copyWith(isRecording: true);
      return;
    }

    if (state.isRecording) {
      final recordedPath = await soundRecorder.stopRecorder();
      state = state.copyWith(isRecording: false);

      if (recordedPath != null) {
        await sendFile(
          file: File(recordedPath),
          type: EnumData.audio,
          chatId: chatId,
          isGroupChat: isGroup,
          username: username,
        );
      }
    }
  }


  void closeRecorder(){
    soundRecorder.closeRecorder();

  }

}


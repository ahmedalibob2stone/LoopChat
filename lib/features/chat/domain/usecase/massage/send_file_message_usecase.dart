import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../repository/massage/chat_message_repository.dart';

class SendFileMessageUseCase {
  final IChatMessageRepository repository;

  SendFileMessageUseCase(this.repository);

  Future<String> execute({
    required File file,
    required String chatId,
    required UserEntity senderUserDate,
    required EnumData massageEnum,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return await repository.sendFileMessage(
      currentUserId: currentUserId,
      file: file,
      chatId: chatId,
      senderUserDate: senderUserDate,
      massageEnum: massageEnum,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }
}

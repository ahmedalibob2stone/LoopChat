import 'package:firebase_auth/firebase_auth.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../repository/massage/chat_message_repository.dart';

class SendTextMessageUseCase {
  final IChatMessageRepository repository;

  SendTextMessageUseCase(this.repository);

  Future<String> execute({
    required String text,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    final serverMessageId = await repository.sendTextMessage(
      currentUserId: currentUserId,
      text: text,
      chatId: chatId,
      sendUser: sendUser,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );

    return serverMessageId;
  }
}

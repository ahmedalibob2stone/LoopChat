import 'package:firebase_auth/firebase_auth.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../repository/massage/chat_message_repository.dart';

class SendGifMessageUseCase {
  final IChatMessageRepository repository;

  SendGifMessageUseCase(this.repository);

  Future<String> execute({
    required String gif,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return await repository.sendGIFMessage(
      currentUserId: currentUserId,
      gif: gif,
      chatId: chatId,
      sendUser: sendUser,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }
}

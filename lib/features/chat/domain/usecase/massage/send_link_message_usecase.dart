import 'package:firebase_auth/firebase_auth.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../presentaion/state/massage/massage replay/massage_replay.dart';
import '../../repository/massage/chat_message_repository.dart';

class SendLinkMessageUseCase {
  final IChatMessageRepository repository;

  SendLinkMessageUseCase(this.repository);

  Future<String> call({
    required String link,
    required String chatId,
    required UserEntity sendUser,
    required MessageReply? messageReply,
    required bool isGroupChat,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return await repository.sendLinkMessage(
      currentUserId: currentUserId,
      link: link,
      chatId: chatId,
      sendUser: sendUser,
      messageReply: messageReply,
      isGroupChat: isGroupChat,
    );
  }
}

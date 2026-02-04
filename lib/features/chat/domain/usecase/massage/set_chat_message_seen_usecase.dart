import 'package:firebase_auth/firebase_auth.dart';
import '../../repository/massage/chat_message_repository.dart';

class SetChatMessageSeenUseCase {
  final IChatMessageRepository repository;

  SetChatMessageSeenUseCase(this.repository);

  Future<void> execute(String chatId, String messageId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.setChatMessageSeen(
      currentUserId: currentUserId,
      chatId: chatId,
      messageId: messageId,
    );
  }
}

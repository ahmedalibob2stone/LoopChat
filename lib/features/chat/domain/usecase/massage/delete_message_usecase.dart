import 'package:firebase_auth/firebase_auth.dart';
import '../../repository/massage/chat_message_repository.dart';

class DeleteMessageUseCase {
  final IChatMessageRepository repository;

  DeleteMessageUseCase(this.repository);

  Future<void> execute({
    required String chatId,
    required String messageId,
  }) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.deleteMessage(
      currentUserId: currentUserId,
      chatId: chatId,
      messageId: messageId,
    );
  }
}

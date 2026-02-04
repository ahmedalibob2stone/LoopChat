import 'package:firebase_auth/firebase_auth.dart';
import '../../entities/message/message_entity.dart';
import '../../repository/massage/chat_message_repository.dart';

class GetStreamMessagesUseCase {
  final IChatMessageRepository repository;

  GetStreamMessagesUseCase(this.repository);

  Stream<List<MessageEntity>> execute(String chatId) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.getStreamMessages(
      currentUserId: currentUserId,
      chatId: chatId,
    );
  }
}

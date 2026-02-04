import 'package:firebase_auth/firebase_auth.dart';
import '../../../repository/contact/user/chat_user_contact_repository.dart';
import '../../../repository/massage/chat_message_repository.dart';

class MarkMessagesAsSeenUseCase {
  final ChatUserContactRepository repositiry;

  MarkMessagesAsSeenUseCase(this.repositiry);

  Future<void> execute(String chatId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repositiry.markMessagesAsSeen(
      currentUserId: currentUserId,
      chatId: chatId,
    );
  }
}

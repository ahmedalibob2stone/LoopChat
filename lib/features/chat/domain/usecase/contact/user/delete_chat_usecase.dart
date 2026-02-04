

  import 'package:firebase_auth/firebase_auth.dart';

  import '../../../repository/contact/user/chat_user_contact_repository.dart';

class DeleteChatUseCase {
    final  ChatUserContactRepository repository;

    DeleteChatUseCase(this.repository);

    Future<void> call({required String receiverId}) {
      final currentUserId = FirebaseAuth.instance.currentUser!.uid;

      return repository.deleteChat(receiverId: receiverId, currentUserUid:currentUserId);
    }
  }

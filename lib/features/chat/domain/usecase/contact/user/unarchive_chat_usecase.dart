

import 'package:firebase_auth/firebase_auth.dart';

import '../../../repository/contact/user/chat_user_contact_repository.dart';

class UnarchiveChatUseCase {
  final ChatUserContactRepository repository;

  UnarchiveChatUseCase({required this.repository});

  Future<void> call(String chatId) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.unarchiveChat(chatId,currentUserId);
  }
}


import 'package:firebase_auth/firebase_auth.dart';

import '../../../entities/contact/contact_entities.dart';
import '../../../repository/contact/user/chat_user_contact_repository.dart';


class GetArchivedChatsUseCase {
  final ChatUserContactRepository repository;

  GetArchivedChatsUseCase({required this.repository});

  Stream<List<ChatContactEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.getArchivedChats(currentUserId);
  }
}

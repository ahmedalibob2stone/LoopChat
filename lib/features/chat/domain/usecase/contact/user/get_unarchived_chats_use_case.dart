
import 'package:firebase_auth/firebase_auth.dart';

import '../../../entities/contact/contact_entities.dart';
import '../../../repository/contact/user/chat_user_contact_repository.dart';


class GetUnarchivedChatsUseCase {
  final ChatUserContactRepository repositiry;

  GetUnarchivedChatsUseCase({required this.repositiry});

  Stream<List<ChatContactEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repositiry.getUnarchivedChats(currentUserId);
  }
}

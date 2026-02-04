


import 'package:firebase_auth/firebase_auth.dart';
import '../../../entities/contact/contact_entities.dart';

import '../../../repository/contact/user/chat_user_contact_repository.dart';

class SearchContactUseCase {
  final ChatUserContactRepository repository;

  SearchContactUseCase({required this.repository});

  Stream<List<ChatContactEntity>> execute(String searchName) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.searchContact(searchName: searchName, currentUserUid: currentUserId);
  }
}

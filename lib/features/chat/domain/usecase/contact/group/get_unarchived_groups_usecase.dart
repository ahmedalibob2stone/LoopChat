

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../group/domain/entities/group_entity.dart';
import '../../../repository/contact/group/chat_group_contact_repository.dart';



class GetUnarchivedGroupsUseCase {
  final ChatGroupContactRepository repository;

  GetUnarchivedGroupsUseCase(this.repository);

  Stream<List<GroupEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.getUnarchivedGroups(currentUserId);

  }

}
